# frozen_string_literal: true

module S3FileHandler
  module File
    class Read < BaseOperation
      attr_reader :bucket_name, :file_key

      def initialize(bucket_name, file_key, client: S3FileHandler.client)
        super(client: client)

        @bucket_name = bucket_name
        @file_key = file_key
      end

      def execute
        handle_aws_errors do
          response = client.get_object(bucket: bucket_name, key: file_key)

          result({ content: response.body.read, metadata: response.metadata })
        end
      end
    end
  end
end
