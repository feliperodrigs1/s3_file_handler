# frozen_string_literal: true

require "s3_file_handler"

RSpec.configure do |config|
  config.example_status_persistence_file_path = ".rspec_status"
  config.disable_monkey_patching!
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  config.before(:all) do
    S3FileHandler.configure do |s3_config|
      s3_config.access_key_id = "fake_access_key"
      s3_config.secret_access_key = "fake_secret_key"
      s3_config.region = "us-east-1"
    end

    Aws.config[:s3] = { stub_responses: true }
  end

  config.after(:each) { S3FileHandler.instance_variable_set(:@client, nil) }
end
