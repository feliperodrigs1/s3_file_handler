# frozen_string_literal: true

require 'spec_helper'

RSpec.describe S3FileHandler::Folder::Delete do
  let(:bucket_name) { 'my-test-bucket' }
  let(:folder_name) { 'my_folder' }
  let(:client) { S3FileHandler.client }

  describe '#execute' do
    context 'when force is false (safe delete)' do
      subject { described_class.new(bucket_name, folder_name, force: false, client: client) }

      context 'and the folder is empty' do
        before do
          client.stub_responses(:list_objects_v2, {
            contents: [{ key: 'my_folder/' }]
          })
        end

        it 'deletes the folder successfully' do
          result = subject.execute

          expect(result.success?).to be(true)
          expect(result.data[:status]).to eq('deleted')
        end
      end

      context 'and the folder is not empty' do
        before do
          client.stub_responses(:list_objects_v2, {
            contents: [{ key: 'my_folder/' }, { key: 'my_folder/secret.txt' }]
          })
        end

        it 'blocks the deletion and returns an error message' do
          result = subject.execute

          expect(result.success?).to be(false)
          expect(result.errors).to include('AWS S3 API error: The folder is not empty. Use force: true to delete it.')
        end
      end
    end

    context 'when force is true (recursive delete)' do
      subject { described_class.new(bucket_name, folder_name, force: true, client: client) }

      before do
        client.stub_responses(:list_objects_v2, {
          contents: [
            { key: 'my_folder/' },
            { key: 'my_folder/file1.png' },
            { key: 'my_folder/file2.txt' }
          ]
        })
        client.stub_responses(:delete_objects, {})
      end

      it 'forcefully deletes the folder and all its contents' do
        result = subject.execute

        expect(result.success?).to be(true)
        expect(result.data[:status]).to eq('force_deleted')
      end
    end
  end
end
