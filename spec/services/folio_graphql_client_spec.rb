# frozen_string_literal: true

require 'rails_helper'

RSpec.describe FolioGraphqlClient do
  subject(:client) { described_class.new(url: 'https://graphql.example.edu') }

  describe '#extended_patron_info' do
    let(:patron_uuid) { 'd7b67ab1-a3f2-45a9-87cc-d867bca8315f' }
    let(:patron) { { 'id' => patron_uuid, 'loans' => [] } }
    let(:error) do
      { message: 'request to https://folio.example.edu/circulation/loans/123 failed, reason: read ECONNRESET' }
    end

    before do
      allow(Honeybadger).to receive(:notify)
    end

    context 'when FOLIO returns the patron' do
      before do
        stub_request(:post, 'https://graphql.example.edu/')
          .to_return(body: { data: { patron: } }.to_json, headers: { 'Content-Type' => 'application/json' })
      end

      it 'returns the patron data' do
        expect(client.extended_patron_info(patron_uuid)).to eq patron
        expect(Honeybadger).not_to have_received(:notify)
      end
    end

    context 'when FOLIO returns errors alongside partial patron data' do
      before do
        stub_request(:post, 'https://graphql.example.edu/')
          .to_return(body: { data: { patron: }, errors: [error] }.to_json, headers: { 'Content-Type' => 'application/json' })
      end

      it 'reports the errors and returns the partial data' do
        expect(client.extended_patron_info(patron_uuid)).to eq patron
        expect(Honeybadger).to have_received(:notify).once
      end
    end

    context 'when FOLIO returns errors and no patron data once' do
      before do
        stub_request(:post, 'https://graphql.example.edu/')
          .to_return({ body: { data: { patron: nil }, errors: [error] }.to_json, headers: { 'Content-Type' => 'application/json' } },
                     { body: { data: { patron: } }.to_json, headers: { 'Content-Type' => 'application/json' } })
      end

      it 'retries the query' do
        expect(client.extended_patron_info(patron_uuid)).to eq patron
        expect(a_request(:post, 'https://graphql.example.edu/')).to have_been_made.twice
      end
    end

    context 'when FOLIO keeps returning errors and no patron data' do
      before do
        stub_request(:post, 'https://graphql.example.edu/')
          .to_return(body: { data: { patron: nil }, errors: [error] }.to_json, headers: { 'Content-Type' => 'application/json' })
      end

      it 'raises an error instead of returning nil' do
        expect { client.extended_patron_info(patron_uuid) }.to raise_error(FolioGraphqlClient::Error, /ECONNRESET/)
        expect(a_request(:post, 'https://graphql.example.edu/')).to have_been_made.twice
      end
    end
  end
end
