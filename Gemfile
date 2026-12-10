source "https://rubygems.org"
ruby "~> 4.0"

gem "rails", "8.1.4.1"

gem "addressable"
gem "bootsnap", require: false
gem "dalli", "~> 4"
gem "dartsass-rails"
gem "gds-api-adapters"
gem "govspeak"
gem "govuk_ab_testing"
gem "govuk_app_config"
gem "govuk_personalisation"
gem "govuk_publishing_components", git: "https://github.com/alphagov/govuk_publishing_components.git", branch: "test-fix-single-page-notification-button-sending-multiple-fetch-requests"
gem "govuk_web_banners"
gem "htmlentities"
gem "plek"
gem "rack-utf8_sanitizer"
gem "rails-i18n"
gem "rails_translation_manager"
gem "rinku", "~> 2.0", require: "rails_rinku"
gem "sprockets-rails"
gem "terser"

group :development do
  gem "better_errors"
  gem "binding_of_caller"
  gem "listen"
end

group :development, :test do
  gem "climate_control"
  gem "debug"
  gem "dotenv-rails"
  gem "erb_lint"
  gem "factory_bot_rails"
  gem "govuk_test"
  gem "pry-byebug"
  gem "rubocop-govuk"
end

group :test do
  gem "capybara"
  gem "govuk_schemas"
  gem "i18n-coverage"
  gem "pact", require: false
  gem "percy-capybara", "~> 5.0"
  gem "rails-controller-testing"
  gem "rspec", require: false
  gem "rspec-rails"
  gem "selenium-webdriver", "~> 4.54"
  gem "simplecov"
  gem "timecop"
  gem "webmock"
end
