# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::Bucket::List do
  let(:client) { S3FileHandler.client }

  subject { described_class.new(client: client) }

  describe '#execute' do
    context 'when listing buckets successfully' do
      before do
        client.stub_responses(:list_buckets, {
          buckets: [
            { name: 'bucket-one' },
            { name: 'bucket-two' }
          ]
        })
      end

      it 'returns a successful Result with an array of bucket names' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:buckets]).to eq(['bucket-one', 'bucket-two'])
        expect(result.errors).to be_empty
      end
    end

    context 'when an AWS error occurs' do
      before do
        client.stub_responses(:list_buckets, ->(context) {
          raise Aws::S3::Errors::ServiceError.new(context, 'Access Denied')
        })
      end

      it 'returns a failed Result' do
        result = subject.execute

        expect(result.success?).to be(false)
        expect(result.errors).to include('AWS S3 API error: Access Denied')
      end
    end
  end
end
