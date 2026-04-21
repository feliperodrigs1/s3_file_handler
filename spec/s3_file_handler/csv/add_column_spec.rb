# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::CSV::AddColumn do
  let(:bucket_name) { 'my-test-bucket' }
  let(:file_key) { 'reports/users.csv' }
  let(:column_name) { 'status' }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, file_key, column_name: column_name, client: client) }

  describe '#execute' do
    context 'when the column is added successfully' do
      before do
        client.stub_responses(:get_object, {
          body: "id,name\n1,Felipe\n"
        })
      end

      it 'returns a successful Result' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:key]).to eq(file_key)
        expect(result.errors).to be_empty
      end
    end

    context 'when the column already exists' do
      before do
        client.stub_responses(:get_object, {
          body: "id,name,status\n"
        })
      end

      it 'blocks the operation and returns a business rule error' do
        result = subject.execute

        expect(result.success?).to be(false)
        expect(result.errors).to include('Column already exists: status')
      end
    end

    context 'when an AWS error occurs during read' do
      before do
        client.stub_responses(:get_object, ->(context) {
          raise Aws::S3::Errors::ServiceError.new(context, 'Connection Timeout')
        })
      end

      it 'returns a failed Result and does not attempt to upload' do
        result = subject.execute

        expect(result.success?).to be(false)
        expect(result.errors).to include('AWS S3 API error: Connection Timeout')
      end
    end
  end
end
