# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::File::Delete do
  let(:bucket_name) { 'my-test-bucket' }
  let(:file_key) { 'pets/pug.jpg' }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, file_key, client: client) }

  describe '#execute' do
    context 'when deletion is successful' do
      it 'returns a successful Result' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:key]).to eq(file_key)
        expect(result.data[:status]).to eq('deleted')
      end
    end

    context 'when an AWS error occurs' do
      before do
        client.stub_responses(:delete_object, ->(context) {
          raise Aws::S3::Errors::ServiceError.new(context, 'Internal Error')
        })
      end

      it 'returns a failed Result' do
        result = subject.execute

        expect(result.success?).to be(false)
        expect(result.errors).to include('AWS S3 API error: Internal Error')
      end
    end
  end
end
