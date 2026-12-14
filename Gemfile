source 'https://rubygems.org'

gem 'rails', '~> 8.1.2'
# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"
# Use sqlite3 as the database (during local development)
gem 'sqlite3', '>= 2.1'
# Use Puma as the app server
gem 'puma', '>= 5.0'
# Bundle and transpile JavaScript in Rails with bun, esbuild, rollup.js, or Webpack.
gem "jsbundling-rails", "~> 1.1"
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"
# Build JSON APIs with ease. Read more: https://github.com/rails/jbuilder
gem 'jbuilder', '~> 2.5'

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]
# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap'

# A gem for simple rails environment specific config
gem 'config'
# CanCanCan is an authorization Gem for rails
gem 'cancancan'
# Use faraday for making HTTP requests
gem 'faraday', '~> 2' # for library hours, Illiad, and Folio clients
gem 'faraday-retry'
gem 'faraday-follow_redirects'
gem 'http' # for Reshare and SymphonyClient
# Use kaminari for pagination
gem 'kaminari'
gem 'bootstrap5-kaminari-views'

gem 'redcarpet'

# Use Honeybadger for exception reporting
gem 'honeybadger'

# Use okcomputer to monitor the application
gem 'okcomputer'

# lograge to reduce noise in logs
gem 'lograge'

# Access an IRB console on exception pages or by using <%= console %> in views
gem 'web-console', group: :development

# Specify Nokogiri to address security concerns
gem 'nokogiri', '>= 1.7.1'

gem 'marc', '~> 1.4' # For computing FOLIO formats from the searchworks_traject_indexer rules

# rack is a webserver interface used by rails.
gem 'rack'

group :test do
  gem 'simplecov', require: false
end

# See https://stackoverflow.com/questions/70500220/rails-7-ruby-3-1-loaderror-cannot-load-such-file-net-smtp
gem 'net-smtp', require: false

gem 'jwt'
gem 'redis', '~> 5.0'
gem 'sidekiq', '~> 8.0'
gem 'whenever', require: false # Work around https://github.com/javan/whenever/issues/831

group :development, :test do
  # Call 'binding.break' anywhere in the code to stop execution and get a debugger console
  gem 'debug', platforms: %i[ mri windows ], require: "debug/prelude"

  # Audits gems for known security defects (use config/bundler-audit.yml to ignore issues)
  gem "bundler-audit", require: false

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Axe for accessibility testing
  gem 'axe-core-rspec'

  # RSpec for testing
  gem 'rspec-rails', '~> 8.0'

  # Capybara for feature/integration tests
  gem 'capybara'

  # factory_bot_rails for creating fixtures in tests
  gem 'factory_bot_rails', '~> 6.4'

  # selenium-webdriver is used by Capybara for driving "browser" tests
  gem 'selenium-webdriver'

  # Rubocop is a static code analyzer to enforce style.
  gem 'rubocop', require: false
  gem 'rubocop-capybara', require: false
  gem 'rubocop-factory_bot', require: false
  gem 'rubocop-performance', require: false
  gem 'rubocop-rails', require: false
  gem 'rubocop-rspec', require: false
  gem 'rubocop-rspec_rails', require: false

  gem 'timecop'

  gem 'herb', '~> 0.10'

  gem 'rails-controller-testing'

  # listen is used by bootsnap to listen to file changes
  gem 'listen'

  # enables live reload for Lookbook in development
  gem "actioncable"

  gem 'webmock'
  gem 'warden-rspec-rails'
end

group :production do
  # Use mysql as the database when running on the server environment
  gem 'mysql2'
  gem 'postgresql'
end

# Use Capistrano for deployment
group :deployment do
  gem 'capistrano', '~> 3.0'
  gem 'capistrano-bundler'
  gem 'capistrano-rails'
  gem 'capistrano-passenger'
  gem 'capistrano-shared_configs'
  gem 'dlss-capistrano'
end

gem "view_component", "~> 4.0"
gem "lookbook"
gem "parslet"

gem 'global_alerts'
gem 'recaptcha'
gem 'warden'
gem 'rack-attack'
gem 'bot_challenge_page'
gem 'rotp'

gem "csv", "~> 3.3"

gem 'json', '~> 2.0' # Pinned until Rails 8.1.4 is released https://github.com/rails/rails/issues/58685
