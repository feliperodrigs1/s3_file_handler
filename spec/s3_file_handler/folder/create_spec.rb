# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::Folder::Create do
  let(:bucket_name) { 'my-test-bucket' }
  let(:folder_name) { 'my_folder' }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, folder_name, client: client) }

  describe '#execute' do
    context 'when folder creation is successful' do
      it 'returns a successful Result with folder data and appends a slash' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:bucket]).to eq(bucket_name)
        expect(result.data[:folder]).to eq('my_folder/')
        expect(result.data[:status]).to eq('created')
        expect(result.errors).to be_empty
      end
    end

    context 'when an AWS error occurs' do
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
