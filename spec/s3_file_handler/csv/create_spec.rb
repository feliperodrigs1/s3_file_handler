# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::CSV::Create do
  let(:bucket_name) { 'my-test-bucket' }
  let(:file_key) { 'reports/users.csv' }
  let(:headers) { ['id', 'name', 'email'] }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, file_key, headers: headers, client: client) }

  describe '#execute' do
    context 'when creation is successful' do
      it 'returns a successful Result' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:key]).to eq(file_key)
        expect(result.errors).to be_empty
      end
    end

    context 'when an AWS error occurs during upload' do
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
