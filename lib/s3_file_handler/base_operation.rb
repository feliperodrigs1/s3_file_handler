# frozen_string_literal: true

module S3FileHandler
  class BaseOperation
    attr_reader :client, :errors

    def initialize(client: S3FileHandler.client)
      @client = client
      @errors = []
    end

    def execute
      raise NotImplementedError, 'Subclasses must implement the execute method'
    end

    protected

    def result(data = nil)
      S3FileHandler::Result.new(data: data, errors: errors)
    end

    def handle_aws_errors
      yield
    rescue Aws::S3::Errors::ServiceError => e
      errors << "AWS S3 API error: #{e.message}"
      result
    rescue StandardError => e
      errors << "Unexpected error: #{e.message}"
      result
    end
  end
end
