# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Feedback form submission' do
  let(:turbo_stream) { { 'Accept' => 'text/vnd.turbo-stream.html' } }

  before do
    stub_current_user(create(:sso_user))
  end

  it 'keeps the form open when a required field is missing' do
    expect do
      post '/feedback', params: { message: '' }, headers: turbo_stream
    end.not_to change(ActionMailer::Base.deliveries, :count)

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include('An email address is required', 'A message is required')
    expect(response.body).not_to include('action="close"')
  end

  it 'rejects spam detected in the user agent' do
    post '/feedback', params: { message: 'one', to: 'test@example.com', user_agent: 'http://spam.example.org' }, headers: turbo_stream

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include('Your message appears to be spam')
  end

  it 'does not send feedback from a plain HTML request' do
    allow(FeedbackMailer).to receive(:submit_feedback)

    expect do
      post '/feedback', params: { message: 'one' }
    end.to raise_error(ActionController::UnknownFormat)
    expect(FeedbackMailer).not_to have_received(:submit_feedback)
  end
end
