# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::Folder::List do
  let(:bucket_name) { 'my-test-bucket' }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, client: client) }

  describe '#execute' do
    context 'when there are folders in the bucket' do
      before do
        client.stub_responses(:list_objects_v2, {
          common_prefixes: [
            { prefix: 'folder_one/' },
            { prefix: 'folder_two/' }
          ]
        })
      end

      it 'returns a successful Result with an array of folder names' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:folders]).to eq(['folder_one/', 'folder_two/'])
      end
    end

    context 'when there are no folders' do
      before { client.stub_responses(:list_objects_v2, { common_prefixes: [] }) }

      it 'returns an empty array' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:folders]).to be_empty
      end
    end
  end
end
