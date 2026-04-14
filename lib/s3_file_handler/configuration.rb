# frozen_string_literal: true

module S3FileHandler
  class Configuration
    attr_accessor :access_key_id, :secret_access_key, :region, :endpoint, :force_path_style

    def initialize
      @force_path_style = false
    end

    def client_options
      opts = {
        region: region || 'us-east-1',
        access_key_id: access_key_id,
        secret_access_key: secret_access_key
      }
      opts[:endpoint] = endpoint if endpoint
      opts[:force_path_style] = force_path_style if force_path_style
      opts
    end
  end
end
