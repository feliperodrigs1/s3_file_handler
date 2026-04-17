# frozen_string_literal: true

require 'csv'

module S3FileHandler
  module CSV
    class Create < BaseOperation
      attr_reader :bucket_name, :file_key, :headers

      def initialize(bucket_name, file_key, headers:, client: S3FileHandler.client)
        super(client: client)

        @bucket_name = bucket_name
        @file_key = file_key
        @headers = headers
      end

      def execute
        csv_string = ::CSV.generate do |csv|
          csv << headers
        end

        S3FileHandler.upload_file(bucket_name, file_key, content: csv_string)
      end
    end
  end
end
