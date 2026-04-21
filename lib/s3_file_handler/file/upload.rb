# frozen_string_literal: true

module S3FileHandler
  module File
    class Upload < BaseOperation
      attr_reader :bucket_name, :file_name, :folder_path, :content, :local_path

      def initialize(bucket_name, file_name, content: nil, local_path: nil, folder_path: nil, client: S3FileHandler.client)
        super(client: client)

        @bucket_name = bucket_name
        @file_name = file_name
        @content = content
        @local_path = local_path
        @folder_path = folder_path
      end

      def execute
        handle_aws_errors do
          body = content || ::File.open(local_path, 'rb')

          client.put_object(
            bucket: bucket_name,
            key: full_key,
            body: body
          )

          result({ bucket: bucket_name, key: full_key, status: 'uploaded' })
        end
      end

      private

      def full_key
        return file_name if folder_path.nil? || folder_path.empty?

        path = folder_path.end_with?('/') ? folder_path : "#{folder_path}/"

        "#{path}#{file_name}"
      end
    end
  end
end
