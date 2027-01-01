# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'bundler', type: :rake do
  before do
    load_default_config
  end

  describe 'bundle:install' do
    it 'bundle install' do
      expect { invoke_all }.to output(output_file('bundle_install')).to_stdout
    end

    it 'passes extra options to bundle install' do
      Mina::Configuration.instance.set(:bundle_options, '--jobs 4')

      expect { invoke_all }.to output(/^bundle install --jobs 4$/).to_stdout
    end

    it 'allows deployment mode to be turned off' do
      Mina::Configuration.instance.set(:bundle_deployment, false)

      expect { invoke_all }.to output(/^bundle config set --local deployment false$/).to_stdout
    end

    it 'does not exclude any groups when bundle_withouts is empty' do
      Mina::Configuration.instance.set(:bundle_withouts, '')

      expect { invoke_all }.not_to output(/--local without/).to_stdout
    end
  end

  describe 'bundle:clean' do
    it 'bundle clean' do
      expect { invoke_all }.to output(output_file('bundle_clean')).to_stdout
    end
  end
end
