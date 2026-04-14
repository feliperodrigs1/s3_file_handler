# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::Bucket::Delete do
  let(:bucket_name) { 'my-test-bucket' }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, client: client) }

  describe '#execute' do
    context 'when deletion is successful' do
      it 'returns a successful Result object' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:bucket]).to eq(bucket_name)
        expect(result.data[:status]).to eq('deleted')
        expect(result.errors).to be_empty
      end
    end

    context 'when the bucket is not empty' do
      before do
        client.stub_responses(:delete_bucket, ->(context) {
          raise Aws::S3::Errors::BucketNotEmpty.new(context, 'The bucket you tried to delete is not empty.')
        })
      end

      it 'returns a failed Result with the error message' do
        result = subject.execute

        expect(result.success?).to be(false)
        expect(result.errors).to include('AWS S3 API error: The bucket you tried to delete is not empty.')
      end
    end
  end
end
