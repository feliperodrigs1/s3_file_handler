# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::Bucket::Exists do
  let(:bucket_name) { 'my-test-bucket' }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, client: client) }

  describe '#execute' do
    context 'when the bucket exists' do
      it 'returns a successful Result with exists as true' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:exists]).to be(true)
        expect(result.errors).to be_empty
      end
    end

    context 'when the bucket does not exist' do
      before { client.stub_responses(:head_bucket, 'NotFound') }

      it 'returns a successful Result with exists as false' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:exists]).to be(false)
        expect(result.errors).to be_empty
      end
    end

    context 'when access to the bucket is forbidden' do
      before { client.stub_responses(:head_bucket, 'Forbidden') }
        
      it 'returns a successful Result with exists as false' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:exists]).to be(false)
        expect(result.errors).to be_empty
      end
    end
  end
end
