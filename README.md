# Mina

![mina](/docs/assets/images/mina.png?raw=true)

Really fast deployer and server automation tool.

## Warning

_Fork of the main Mina project, updated for usage with Ruby 3.3 and above, and Bundler 4 and above._

This fork is not published on RubyGems: `gem install mina` installs the [original project](https://github.com/mina-deploy/mina).

Mina works really fast because it's a deploy Bash script generator. It
generates an entire procedure as a Bash script and runs it remotely in the
server.

Compare this to the likes of [Capistrano](https://github.com/capistrano/capistrano), where it opens an SSH connection and runs each command in sequence, Mina only creates a SSH session and sends *one* command.

Installation
----------------

Add Mina to your application's `Gemfile`:

```ruby
gem 'mina', github: 'tomnatt/mina', require: false
```

Then install it and create a sample `config/deploy.rb`:

    $ bundle install
    $ bundle exec mina init

Requirements
----------------

- Ruby 3.3 or greater on the machine you deploy from.
- Bundler 2.1 or greater on the server, if you use `mina/bundler` or `mina/rails`. Bundler 4 is supported.

For older versions of Ruby, please use the [original project](https://github.com/mina-deploy/mina).

Documentation
----------------

For quick start check out [Getting started guide](docs/getting_started.md)

For migrating your current 0.3.x deploy scripts, please look at the [migrating guide](docs/migrating.md)

For FAQ please visit the [faq](docs/faq.md)

If you are missing some plugins check the [3rd party plugins doc](docs/3rd_party_plugins.md)

For other documentation please visit the [docs](docs)

License
----------------

Released under the [MIT License](https://www.opensource.org/licenses/mit-license.php).

Credits
----------------

The original Mina project is maintained and sponsored by [Infinum](https://infinum.com).

You can reach us on twitter [Stef](https://twitter.com/_Beast_) & [Infinum](https://twitter.com/infinum).

© 2021 Infinum
