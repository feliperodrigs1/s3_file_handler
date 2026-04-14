# frozen_string_literal: true

require "aws-sdk-s3"
require_relative "s3_file_handler/version"
require_relative "s3_file_handler/configuration"
require_relative "s3_file_handler/result"
require_relative "s3_file_handler/base_operation"
require_relative "s3_file_handler/bucket/create"
require_relative "s3_file_handler/bucket/delete"
require_relative "s3_file_handler/bucket/list"
require_relative "s3_file_handler/bucket/exists"

module S3FileHandler
  class Error < StandardError; end
  
  class << self
    attr_accessor :configuration

    def configure
      self.configuration ||= Configuration.new
      yield(configuration) if block_given?
      configuration
    end

    def client
      raise Error, 'S3FileHandler is not configured. Please call S3FileHandler.configure and set the necessary credentials.' unless configuration

      @client ||= Aws::S3::Client.new(configuration.client_options)
    end

    def create_bucket(bucket_name)
      Bucket::Create.new(bucket_name).execute
    end

    def delete_bucket(bucket_name)
      Bucket::Delete.new(bucket_name).execute
    end

    def list_buckets
      Bucket::List.new.execute
    end

    def bucket_exists?(bucket_name)
      Bucket::Exists.new(bucket_name).execute
    end
  end
end
