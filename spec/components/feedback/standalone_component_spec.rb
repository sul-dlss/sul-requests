# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Feedback::StandaloneComponent, type: :component do
  before do
    allow(vc_test_controller).to receive(:current_user).and_return(build(:sso_user))
    render_inline(described_class.new(reporting_url: 'http://www.example.com/some/page'))
  end

  it 'renders the standalone form with its fields and submit button' do
    expect(page).to have_field('form_format', type: :hidden, with: 'standalone')
    expect(page).to have_field('url', type: :hidden, with: 'http://www.example.com/some/page')
    expect(page).to have_field('Name') { |field| field[:required].nil? }
    expect(page).to have_field('Email', type: :email) { |field| field[:required] }
    expect(page).to have_field('Message', type: :textarea) { |field| field[:required] }
    expect(page).to have_button('Submit')
    expect(page).to have_no_button('Close')
  end
end
