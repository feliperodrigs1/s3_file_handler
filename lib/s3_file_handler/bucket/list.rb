
module S3FileHandler
  module Bucket
    class List < BaseOperation
      def execute
        handle_aws_errors do
          buckets = client.list_buckets.buckets.map(&:name)
          
          result({ buckets: buckets })
        end
      end
    end
  end
end
