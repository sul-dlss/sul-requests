# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Feedback::ModalComponent, type: :component do
  before do
    allow(vc_test_controller).to receive(:current_user).and_return(build(:sso_user))
    with_request_url '/patron_requests/new' do
      render_inline(described_class.new)
    end
  end

  it 'reports from the current page' do
    expect(page).to have_text('Reporting from:')
    expect(page).to have_text('http://test.host/patron_requests/new')
    expect(page).to have_field('url', type: :hidden, with: 'http://test.host/patron_requests/new')
  end

  it 'opens the form in a new tab that can show its result in this window' do
    expect(page).to have_link('Open form in new tab', href: '/feedback') do |link|
      link[:target] == '_blank' && link[:rel] == 'opener'
    end
  end

  it 'submits the modal form from the footer' do
    expect(page).to have_field('Message', type: :textarea)
    expect(page).to have_button('Submit', type: 'submit') { |button| button[:form] == 'feedback-modal-form' }
    expect(page).to have_button('Close', type: 'button')
    expect(page).to have_no_field('form_format', type: :hidden)
  end
end
