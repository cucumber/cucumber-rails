# frozen_string_literal: true

called_from_env_rb = caller.detect { |f| f.include? '/env.rb:' }

if called_from_env_rb
  env_caller = File.dirname(called_from_env_rb)

  require 'rails'
  require 'cucumber/rails/application'
  ENV['RAILS_ENV'] ||= 'test'
  ENV['RAILS_ROOT'] ||= File.expand_path("#{env_caller}/../..")
  require File.expand_path("#{ENV.fetch('RAILS_ROOT')}/config/environment")
  require 'cucumber/rails/action_dispatch'

  # require 'rails/test_help'
  require 'active_support/test_case'
  require 'action_controller'
  require 'action_controller/test_case'
  require 'action_dispatch/testing/integration'
  require 'rails/generators/test_case'

  if defined?(ActiveRecord::Base)
    begin
      ActiveRecord::Migration.maintain_test_schema!
    rescue ActiveRecord::PendingMigrationError => e
      puts e.to_s.strip
      exit 1
    end

    ActiveSupport.on_load(:active_support_test_case) do
      include ActiveRecord::TestDatabases
      include ActiveRecord::TestFixtures

      self.fixture_path = "#{Rails.root}/test/fixtures/"
      self.file_fixture_path = fixture_path + "files"
    end

    ActiveSupport.on_load(:action_dispatch_integration_test) do
      self.fixture_path = ActiveSupport::TestCase.fixture_path
    end
  else
    ActiveSupport.on_load(:active_support_test_case) do
      self.file_fixture_path = "#{Rails.root}/test/fixtures/files"
    end
  end

  # :enddoc:

  ActiveSupport.on_load(:action_controller_test_case) do
    def before_setup # :nodoc:
      @routes = Rails.application.routes
      super
    end
  end

  ActiveSupport.on_load(:action_dispatch_integration_test) do
    def before_setup # :nodoc:
      @routes = Rails.application.routes
      super
    end
  end

  require 'cucumber/rails/world'
  require 'cucumber/rails/hooks'
  require 'cucumber/rails/capybara'
  require 'cucumber/rails/database/strategy'
  require 'cucumber/rails/database/deletion_strategy'
  require 'cucumber/rails/database/null_strategy'
  require 'cucumber/rails/database/shared_connection_strategy'
  require 'cucumber/rails/database/truncation_strategy'
  require 'cucumber/rails/database'

  MultiTest.disable_autorun if MultiTest.respond_to?(:disable_autorun)
else
  warn <<~MESSAGE
    WARNING: Cucumber-rails has been required outside of env.rb. The rest of loading is being deferred until env.rb is called.

    To avoid this warning, move `gem 'cucumber-rails', require: false` under `group :test` in your Gemfile.
    If it is already in the `:test` group, be sure you are specifying 'require: false'.
  MESSAGE
end
