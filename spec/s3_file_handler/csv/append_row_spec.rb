# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::CSV::AppendRow do
  let(:bucket_name) { 'my-test-bucket' }
  let(:file_key) { 'reports/users.csv' }
  let(:row_data) { ['1', 'John Doe', 'foo@example.com'] }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, file_key, row_data: row_data, client: client) }

  describe '#execute' do
    context 'when appending is successful' do
      before do
        client.stub_responses(:get_object, {
          body: "id,name,email\n"
        })
      end

      it 'returns a successful Result from the upload operation' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:key]).to eq(file_key)
        expect(result.errors).to be_empty
      end
    end

    context 'when the file does not exist' do
      before do
        client.stub_responses(:get_object, ->(context) {
          raise Aws::S3::Errors::NoSuchKey.new(context, 'The specified key does not exist.')
        })
      end

      it 'returns a failed Result originating from the read operation' do
        result = subject.execute

        expect(result.success?).to be(false)
        expect(result.errors).to include('AWS S3 API error: The specified key does not exist.')
      end
    end
  end
end
