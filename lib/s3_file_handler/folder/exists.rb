# frozen_string_literal: true

module S3FileHandler
  module Folder
    class Exists < BaseOperation
      attr_reader :bucket_name, :folder_name

      def initialize(bucket_name, folder_name, client: S3FileHandler.client)
        super(client: client)

        @bucket_name = bucket_name
        @folder_name = folder_name.end_with?('/') ? folder_name : "#{folder_name}/"
      end

      def execute
        handle_aws_errors do
          response = client.list_objects_v2(
            bucket: bucket_name,
            prefix: folder_name,
            max_keys: 1
          )
          
          result({ exists: response.key_count > 0 })
        end
      end
    end
  end
end
