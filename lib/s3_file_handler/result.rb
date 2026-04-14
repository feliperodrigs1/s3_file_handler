# frozen_string_literal: true

module S3FileHandler
  class Result
    attr_reader :data, :errors

    def initialize(data: nil, errors: [])
      @data = data
      @errors = Array(errors)
    end

    def success?
      @errors.empty?
    end

    def failure?
      !success?
    end
  end
end
