# frozen_string_literal: true

require "aws-sdk-s3"
require_relative "s3_file_handler/version"
require_relative "s3_file_handler/configuration"
require_relative "s3_file_handler/result"
require_relative "s3_file_handler/base_operation"

Dir[File.join(__dir__, "s3_file_handler", "{bucket,csv,file,folder}", "*.rb")].sort.each do |file|
  require file
end

OPERATIONS_MAP = {
  create_bucket:  'Bucket::Create',
  delete_bucket:  'Bucket::Delete',
  list_buckets:   'Bucket::List',
  bucket_exists?: 'Bucket::Exists',
  create_folder:  'Folder::Create',
  delete_folder:  'Folder::Delete',
  list_folders:   'Folder::List',
  folder_exists?: 'Folder::Exists',
  upload_file:    'File::Upload',
  read_file:      'File::Read',
  delete_file:    'File::Delete',
  file_exists?:   'File::Exists',
  create_csv:     'CSV::Create',
  add_csv_column: 'CSV::AddColumn',
  append_csv_row: 'CSV::AppendRow'
}.freeze

module S3FileHandler
  class Error < StandardError; end
  
  class << self
    attr_accessor :configuration

    def configure
      self.configuration ||= Configuration.new
      yield(configuration) if block_given?
      configuration
    end

    def client
      raise Error, 'S3FileHandler is not configured. Please call S3FileHandler.configure and set the necessary credentials.' unless configuration

      @client ||= Aws::S3::Client.new(configuration.client_options)
    end

    ::OPERATIONS_MAP.each do |method_name, class_name|
      define_method(method_name) do |*args, **kwargs|
        klass = const_get("S3FileHandler::#{class_name}")
        klass.new(*args, **kwargs).execute
      end
    end
  end
end
