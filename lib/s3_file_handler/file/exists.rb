# frozen_string_literal: true

module S3FileHandler
  module File
    class Exists < BaseOperation
      attr_reader :bucket_name, :file_key

      def initialize(bucket_name, file_key, client: S3FileHandler.client)
        super(client: client)

        @bucket_name = bucket_name
        @file_key = file_key
      end

      def execute
        client.head_object(bucket: bucket_name, key: file_key)
        result({ exists: true })
      rescue Aws::S3::Errors::NotFound
        result({ exists: false })
      rescue Aws::S3::Errors::ServiceError => e
        errors << "AWS S3 API error: #{e.message}"
        result
      end
    end
  end
end
