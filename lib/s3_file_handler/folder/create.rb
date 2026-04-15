# frozen_string_literal: true

module S3FileHandler
  module Folder
    class Create < BaseOperation
      attr_reader :bucket_name, :folder_name

      def initialize(bucket_name, folder_name, client: S3FileHandler.client)
        super(client: client)

        @bucket_name = bucket_name
        @folder_name = folder_name.end_with?('/') ? folder_name : "#{folder_name}/"
      end

      def execute
        handle_aws_errors do
          client.put_object(
            bucket: bucket_name,
            key: folder_name
          )

          result({ bucket: bucket_name, folder: folder_name, status: 'created' })
        end
      end
    end
  end
end
