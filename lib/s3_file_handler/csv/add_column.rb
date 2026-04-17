# frozen_string_literal: true

require 'csv'

module S3FileHandler
  module CSV
    class AddColumn < BaseOperation
      attr_reader :bucket_name, :file_key, :column_name

      def initialize(bucket_name, file_key, column_name:, client: S3FileHandler.client)
        super(client: client)

        @bucket_name = bucket_name
        @file_key = file_key
        @column_name = column_name.to_s
      end

      def execute
        read_result = S3FileHandler.read_file(bucket_name, file_key)
        return read_result unless read_result.success?

        raw_csv = read_result.data[:content]
        parsed_csv = ::CSV.parse(raw_csv, headers: true)

        headers = parsed_csv.headers || []

        if headers.include?(column_name)
          errors << "Column already exists: #{column_name}"
          return result
        end

        headers << column_name

        new_csv_content = ::CSV.generate do |csv|
          csv << headers
          
          parsed_csv.each do |row|
            row[column_name] = ""
            
            csv << headers.map { |h| row[h] }
          end
        end

        S3FileHandler.upload_file(bucket_name, file_key, content: new_csv_content)
      end
    end
  end
end
