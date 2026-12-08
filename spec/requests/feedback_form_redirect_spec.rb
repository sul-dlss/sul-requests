# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Feedback form redirect' do
  before do
    stub_current_user(create(:sso_user))
    allow(FeedbackMailer).to receive(:submit_feedback)
      .and_return(instance_double(ActionMailer::MessageDelivery, deliver_now: true))
  end

  it 'redirects back to the page the feedback came from' do
    post '/feedback', params: { message: 'one', url: 'http://www.example.com/some/page' }

    expect(response).to redirect_to('http://www.example.com/some/page')
  end

  it 'does not redirect to another site' do
    post '/feedback', params: { message: 'one', url: 'https://evil.example.org/' }

    expect(response).to redirect_to(root_url)
  end
end
