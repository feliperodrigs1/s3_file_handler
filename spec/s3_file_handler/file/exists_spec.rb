# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::File::Exists do
  let(:bucket_name) { 'my-test-bucket' }
  let(:file_key) { 'pets/pug.jpg' }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, file_key, client: client) }

  describe '#execute' do
    context 'when the file exists' do
      it 'returns true' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:exists]).to be(true)
      end
    end

    context 'when the file does not exist' do
      before do
        client.stub_responses(:head_object, 'NotFound')
      end

      it 'returns false' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:exists]).to be(false)
      end
    end

    context 'when an unexpected AWS error occurs' do
      before do
        client.stub_responses(:head_object, ->(context) {
          raise Aws::S3::Errors::ServiceError.new(context, 'Access Denied')
        })
      end

      it 'catches the error and returns a failed Result' do
        result = subject.execute

        expect(result.success?).to be(false)
        expect(result.errors).to include('AWS S3 API error: Access Denied')
      end
    end
  end
end
