# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Aeon::UpdateResponseService do
  describe '#next_requests' do
    it 'sorts requests that have no title alongside requests that do' do
      titled = build(:aeon_request, transaction_number: 1, item_title: 'A title')
      untitled = build(:aeon_request, transaction_number: 2, item_title: nil)

      service = described_class.new([titled, untitled], [titled])

      expect(service.next_requests.to_a).to eq [untitled, titled]
    end
  end
end
