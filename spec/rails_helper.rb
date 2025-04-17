# spec/rails_helper.rb

require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
abort("The Rails environment is running in production mode!") if Rails.env.production?

require 'rspec/rails'
require 'simplecov'
require 'devise'
require 'support/controller_macros'

SimpleCov.start 'rails'

# Automatically require all files in spec/support (except *_spec.rb)
Dir[Rails.root.join('spec/support/**/*.rb')].each { |f| require f }

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

RSpec.configure do |config|
  # === Devise ===
  config.include Devise::TestHelpers, type: :controller
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include Devise::Test::ControllerHelpers, type: :controller
  config.include Devise::Test::IntegrationHelpers, type: :feature
  config.include DeviseSpecHelper, type: :controller 
  config.include Warden::Test::Helpers
  


  # This line enables render_template matcher
  config.include Rails::Controller::Testing::TemplateAssertions, type: :controller
  config.include Rails::Controller::Testing::Integration, type: :controller
  config.include Rails::Controller::Testing::TestProcess, type: :controller



  # === Fixture & Factory Settings ===
  config.fixture_path = "#{::Rails.root}/spec/fixtures"
  config.include FactoryBot::Syntax::Methods

  # config.before(:each, type: :controller) do
  #   @request.env['devise.mapping'] = Devise.mappings[:user]
  # end
  # config.before(:each, type: :request) do
  #   @request.env["devise.mapping"] = Devise.mappings[:user] if defined?(@request)
  # end

  # === DatabaseCleaner ===
  config.use_transactional_fixtures = false

  config.before(:suite) do
    DatabaseCleaner.clean_with(:truncation)
    Faker::UniqueGenerator.clear
  end

  config.before(:each) do
    DatabaseCleaner.strategy = :transaction
    DatabaseCleaner.start
  end

  config.after(:each) do
    DatabaseCleaner.clean
  end

  # === Misc ===
  config.filter_rails_from_backtrace!
  # config.infer_spec_type_from_file_location! # optional but recommended
end

# === Shoulda Matchers ===
Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end


