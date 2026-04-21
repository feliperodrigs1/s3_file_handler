# frozen_string_literal: true

require 'csv'

module S3FileHandler
  module CSV
    class AppendRow < BaseOperation
      attr_reader :bucket_name, :file_key, :row_data

      def initialize(bucket_name, file_key, row_data:, client: S3FileHandler.client)
        super(client: client)

        @bucket_name = bucket_name
        @file_key = file_key
        @row_data = row_data
      end

      def execute
        read_result = S3FileHandler.read_file(bucket_name, file_key)
        return read_result unless read_result.success?

        new_csv_content = ::CSV.generate do |csv|
          csv << ::CSV.parse(read_result.data[:content]).flatten if read_result.data[:content]
          
          csv << row_data
        end

        S3FileHandler.upload_file(bucket_name, file_key, content: new_csv_content)
      end
    end
  end
end
