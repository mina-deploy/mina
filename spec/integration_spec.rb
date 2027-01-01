# frozen_string_literal: true

require 'spec_helper'
require 'tmpdir'

# Runs bin/mina against a temporary directory, with a stub in place of ssh,
# so the generated bash is executed rather than only compared as text.
RSpec.describe 'generated scripts' do
  let(:server) { Dir.mktmpdir }
  let(:current) { "#{server}/current" }
  let(:lock) { "#{server}/deploy.lock" }

  before do
    FileUtils.mkdir_p(["#{server}/releases", "#{server}/config"])
    File.write("#{server}/config/deploy.rb", <<~RUBY)
      require 'mina/deploy'
      set :domain, 'stubbed'
      set :deploy_to, '#{server}'

      task(:deploy) { deploy { command 'touch app' } }
      task(:broken_build) { deploy { command 'false' } }
      task(:broken_launch) { deploy { on(:launch) { command 'false' } } }
    RUBY
  end

  after { FileUtils.remove_entry(server) }

  def mina(task, env = {})
    env = { 'PATH' => "#{Mina.root_path('spec/support/bin')}:#{ENV.fetch('PATH')}", 'NO_COLOR' => '1' }.merge(env)
    command = [RbConfig.ruby, "-I#{Mina.root_path('lib')}", "-I#{Mina.root_path('tasks')}", Mina.root_path('bin/mina'), task]
    output, status = Open3.capture2e(env, *command, chdir: server)
    [status.success?, output]
  end

  def releases
    Dir.children("#{server}/releases").sort
  end

  describe 'deploy' do
    it 'creates a release, links it and unlocks' do
      expect(mina('deploy')).to match([true, /Deployed version 1/])
      expect(File.readlink(current)).to eq("#{server}/releases/1")
      expect(File).not_to exist(lock)
    end

    it 'lets only one of two simultaneous deploys through' do
      results = Array.new(2) { Thread.new { mina('deploy', 'SLOW_LS' => '1') } }.map(&:value)

      expect(results).to contain_exactly([true, /Deployed version 1/], [false, /another deployment is ongoing/])
      expect(Dir.children("#{server}/releases/1")).to eq(['app'])
      expect(File).not_to exist(lock)
    end

    it 'leaves the lock of another deploy in place' do
      FileUtils.touch(lock)

      expect(mina('deploy')).to match([false, /another deployment is ongoing/])
      expect(File).to exist(lock)
      expect(releases).to be_empty
    end

    it 'says so when the lock file cannot be created' do
      expect(mina('deploy', 'lock_file' => 'missing/deploy.lock')).to match([false, /could not create the lock file/])
      expect(releases).to be_empty
    end

    it 'removes the current symlink when the first deploy fails to launch' do
      expect(mina('broken_launch')).to match([false, /Deploy failed/])
      expect(File).not_to be_symlink(current)
      expect([releases, File.exist?(lock)]).to eq([[], false])
    end

    ['broken_build', 'broken_launch'].each do |task|
      it "goes back to the previous release after #{task}" do
        mina('deploy')

        expect(mina(task)).to match([false, /Deploy failed/])
        expect(File.realpath(current)).to eq(File.realpath("#{server}/releases/1"))
        expect([releases, File.exist?(lock)]).to eq([['1'], false])
      end
    end
  end

  describe 'rollback' do
    it 'goes back to the previous release' do
      2.times { mina('deploy') }

      expect(mina('rollback').first).to be(true)
      expect(File.readlink(current)).to eq("#{server}/releases/1")
      expect(releases).to eq(['1'])
    end

    it 'refuses to delete the only release' do
      mina('deploy')

      expect(mina('rollback')).to match([false, /no previous release/])
      expect(File.readlink(current)).to eq("#{server}/releases/1")
      expect(releases).to eq(['1'])
    end
  end
end
