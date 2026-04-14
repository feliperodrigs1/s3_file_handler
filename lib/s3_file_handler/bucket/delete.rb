# frozen_string_literal: true

module S3FileHandler
  module Bucket
    class Delete < BaseOperation
      attr_reader :bucket_name

      def initialize(bucket_name, client: S3FileHandler.client)
        super(client: client)
        @bucket_name = bucket_name
      end

      def execute
        handle_aws_errors do
          client.delete_bucket(bucket: bucket_name)

          result({ bucket: bucket_name, status: 'deleted' })
        end
      end
    end
  end
end
