# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::Folder::Exists do
  let(:bucket_name) { 'my-test-bucket' }
  let(:folder_name) { 'my_folder' }
  let(:client) { S3FileHandler.client }

  subject { described_class.new(bucket_name, folder_name, client: client) }

  describe '#execute' do
    context 'when the folder exists' do
      before do
        client.stub_responses(:list_objects_v2, {
          key_count: 1,
          contents: [{ key: 'my_folder/' }]
        })
      end

      it 'returns true' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:exists]).to be(true)
      end
    end

    context 'when the folder does not exist' do
      before { client.stub_responses(:list_objects_v2, { key_count: 0, contents: [] }) }

      it 'returns false' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:exists]).to be(false)
      end
    end
  end
end
