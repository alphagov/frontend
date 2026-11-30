# Add your own tasks in files placed in lib/tasks ending in .rake,
# for example lib/tasks/capistrano.rake, and they will automatically be available to Rake.

begin
  require "pact/tasks"
  require "rspec/core/rake_task"
  RSpec::Core::RakeTask.new
rescue LoadError
  # Pact/RSpec not available in all environments
end

begin
  require "rspec/core/rake_task"

  RSpec::Core::RakeTask.new(:pact_verify_v2) do |task|
    task.pattern = "spec/pact/consumers/**/*_spec.rb"
    task.rspec_opts = "--tag pact_v2"
  end

  namespace :pact do
    desc "Pact v2 verification"
    task verify_v2: :pact_verify_v2
  end
rescue LoadError
  # Pact isn't available in all environments
end

require File.expand_path("config/application", __dir__)

Rails.application.load_tasks

Rake::Task[:default].clear if Rake::Task.task_defined?(:default)

task default: %i[lint spec jasmine pact:verify_v2]
