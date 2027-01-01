# frozen_string_literal: true

require 'mina/default'

set :bundle_bin, 'bundle'
set :bundle_path, 'vendor/bundle'
set :bundle_withouts, 'development test'
set :bundle_deployment, true
set :bundle_options, ''
set :shared_dirs, fetch(:shared_dirs, []).push(fetch(:bundle_path))

namespace :bundle do
  desc 'Install gem dependencies using Bundler.'
  task :install do
    comment %(Installing gem dependencies using Bundler)
    # Saved in the release's .bundle/config, so later `bundle exec` calls use the same settings.
    command %(#{fetch(:bundle_bin)} config set --local deployment #{fetch(:bundle_deployment)})
    command %(#{fetch(:bundle_bin)} config set --local path "#{fetch(:bundle_path)}")
    withouts = fetch(:bundle_withouts).to_s
    command %(#{fetch(:bundle_bin)} config set --local without "#{withouts}") unless withouts.empty?
    command %(#{fetch(:bundle_bin)} install #{fetch(:bundle_options)})
  end

  desc 'Cleans up unused gems in your bundler directory'
  task :clean do
    comment %(Cleaning up unused gems)
    command %(#{fetch(:bundle_bin)} clean)
  end
end
