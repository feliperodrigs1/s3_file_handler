# frozen_string_literal: true

module S3FileHandler
  module Bucket
    class Exists < BaseOperation
      attr_reader :bucket_name

      def initialize(bucket_name, client: S3FileHandler.client)
        super(client: client)
        @bucket_name = bucket_name
      end

      def execute
        client.head_bucket(bucket: bucket_name)
        result({ exists: true })
      rescue Aws::S3::Errors::NotFound, Aws::S3::Errors::Forbidden
        result({ exists: false })
      rescue Aws::S3::Errors::ServiceError => e
        errors << "AWS S3 API error: #{e.message}"
        result
      rescue StandardError => e
        errors << "Unexpected error: #{e.message}"
        result
      end
    end
  end
end
