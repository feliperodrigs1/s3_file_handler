# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::File::Read do
  let(:bucket_name) { 'my-test-bucket' }
  let(:file_key) { 'pets/pug.jpg' }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, file_key, client: client) }

  describe '#execute' do
    context 'when reading is successful' do
      before do
        client.stub_responses(:get_object, {
          body: 'fake image content',
          metadata: { 'type' => 'image/jpeg' }
        })
      end

      it 'returns a successful Result with the file content and metadata' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:content]).to eq('fake image content')
        expect(result.data[:metadata]).to eq({ 'type' => 'image/jpeg' })
      end
    end

    context 'when the file is not found' do
      before do
        client.stub_responses(:get_object, ->(context) {
          raise Aws::S3::Errors::NoSuchKey.new(context, 'The specified key does not exist.')
        })
      end

      it 'returns a failed Result with the error message' do
        result = subject.execute

        expect(result.success?).to be(false)
        expect(result.errors).to include('AWS S3 API error: The specified key does not exist.')
      end
    end
  end
end
