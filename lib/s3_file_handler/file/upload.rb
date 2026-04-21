# frozen_string_literal: true

module S3FileHandler
  module File
    class Upload < BaseOperation
      attr_reader :bucket_name, :file_key, :content, :local_path

      def initialize(bucket_name, file_key, content: nil, local_path: nil, client: S3FileHandler.client)
        super(client: client)

        @bucket_name = bucket_name
        @file_key = file_key
        @content = content
        @local_path = local_path
      end

      def execute
        handle_aws_errors do
          body = content || ::File.open(local_path, 'rb')

          client.put_object(
            bucket: bucket_name,
            key: file_key,
            body: body
          )

          result({ bucket: bucket_name, key: file_key, status: 'uploaded' })
        end
      end
    end
  end
end
