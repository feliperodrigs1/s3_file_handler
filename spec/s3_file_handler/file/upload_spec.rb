# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::File::Upload do
  let(:bucket_name) { 'my-test-bucket' }
  let(:file_key) { 'pug.jpg' }
  let(:client) { S3FileHandler.client }

  describe '#execute' do
    context 'when uploading with raw content' do
      subject { described_class.new(bucket_name, file_key, content: 'raw memory data', client: client) }

      it 'returns a successful Result with the correct key' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:key]).to eq('pug.jpg')
        expect(result.data[:status]).to eq('uploaded')
      end
    end

    context 'when uploading with a local path' do
      subject { described_class.new(bucket_name, 'pets/pug.jpg', local_path: 'tmp/pug.jpg', client: client) }

      before { allow(::File).to receive(:open).and_return(StringIO.new('fake image data')) }

      it 'returns a successful Result with the full key' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:key]).to eq('pets/pug.jpg')
        expect(result.data[:status]).to eq('uploaded')
      end
    end

    context 'when an AWS error occurs' do
      subject { described_class.new(bucket_name, file_key, content: 'data', client: client) }

      before do
        client.stub_responses(:put_object, ->(context) {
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
