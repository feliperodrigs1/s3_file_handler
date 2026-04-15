# frozen_string_literal: true

module S3FileHandler
  module Folder
    class Delete < BaseOperation
      attr_reader :bucket_name, :folder_name, :force

      def initialize(bucket_name, folder_name, force: false, client: S3FileHandler.client)
        super(client: client)

        @bucket_name = bucket_name
        @folder_name = folder_name.end_with?('/') ? folder_name : "#{folder_name}/"
        @force = force
      end

      def execute
        handle_aws_errors do
          force ? delete_recursively : delete_empty_folder
        end
      end

      private

      def delete_empty_folder
        if has_contents?
          errors << "AWS S3 API error: The folder is not empty. Use force: true to delete it."
          return result
        end

        client.delete_object(bucket: bucket_name, key: folder_name)
        result({ bucket: bucket_name, folder: folder_name, status: 'deleted' })
      end

      def has_contents?
        response = client.list_objects_v2(bucket: bucket_name, prefix: folder_name, max_keys: 2)
        response.contents.any? { |obj| obj.key != folder_name }
      end

      def delete_recursively
        client.list_objects_v2(bucket: bucket_name, prefix: folder_name).each_page do |page|
          next if page.contents.empty?
          
          keys_to_delete = page.contents.map { |obj| { key: obj.key } }
          
          client.delete_objects(
            bucket: bucket_name,
            delete: { objects: keys_to_delete }
          )
        end
        
        result({ bucket: bucket_name, folder: folder_name, status: 'force_deleted' })
      end
    end
  end
end
