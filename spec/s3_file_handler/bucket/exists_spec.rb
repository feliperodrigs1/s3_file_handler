# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::Bucket::Exists do
  let(:bucket_name) { 'my-test-bucket' }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, client: client) }

  describe '#execute' do
    context 'when the bucket exists' do
      it 'returns true' do
        result = subject.execute

        expect(result).to be(true)
      end
    end

    context 'when the bucket does not exist' do
      before { client.stub_responses(:head_bucket, 'NotFound') }

      it 'returns false' do
        result = subject.execute

        expect(result).to be(false)
      end
    end

    context 'when access to the bucket is forbidden' do
      before { client.stub_responses(:head_bucket, 'Forbidden') }
        
      it 'returns false' do
        result = subject.execute

        expect(result).to be(false)
      end
    end
  end
end
