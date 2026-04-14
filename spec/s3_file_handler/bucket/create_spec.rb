# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::Bucket::Create do
  let(:bucket_name) { 'my-test-bucket' }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, client: client) }

  describe '#execute' do
    context 'when creation is successful' do
      it 'returns a successful Result object with bucket data' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.failure?).to be(false)
        expect(result.data[:bucket]).to eq(bucket_name)
        expect(result.data[:status]).to eq('created')
        expect(result.errors).to be_empty
      end
    end

    context 'when AWS returns an error' do
      before do
        client.stub_responses(:create_bucket, ->(context) {
          raise Aws::S3::Errors::BucketAlreadyExists.new(context, 'The bucket already exists.')
        })
      end

      it 'catches the exception and returns a Result with errors' do
        result = subject.execute

        expect(result.success?).to be(false)
        expect(result.data).to be_nil
        expect(result.errors).to include('AWS S3 API error: The bucket already exists.')
      end
    end
  end
end
