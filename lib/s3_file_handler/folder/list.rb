# frozen_string_literal: true

module S3FileHandler
  module Folder
    class List < BaseOperation
      attr_reader :bucket_name, :prefix

      def initialize(bucket_name, prefix_path: '', client: S3FileHandler.client)
        super(client: client)

        @bucket_name = bucket_name
        @prefix = prefix_path.empty? || prefix_path.end_with?('/') ? prefix_path : "#{prefix_path}/"
      end

      def execute
        handle_aws_errors do
          response = client.list_objects_v2(
            bucket: bucket_name,
            prefix: prefix,
            delimiter: '/'
          )
          
          folders = response.common_prefixes.map(&:prefix)
          result({ folders: folders })
        end
      end
    end
  end
end
