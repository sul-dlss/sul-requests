# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AeonUsersController do
  let(:visitor) { User.create!(name: 'Former User', email: 'former@example.com') }
  let(:aeon_client) { instance_spy(AeonClient) }
  let(:aeon_user) do
    Aeon::User.new(username: visitor.email, email_address: visitor.email, auth_type: 'Default', cleared: 'Yes')
  end
  let(:registration_params) do
    { aeon_terms: '1', referrer: '/', full_name: visitor.name, email_address: visitor.email,
      address: '123 Street', city: 'Stanford', state_or_province: 'CA', zip_code: '94305', country: 'USA' }
  end

  before do
    visitor.otp_authenticated = true
    stub_current_user(visitor)
    allow(visitor).to receive(:aeon).and_return(aeon_user)
    allow(controller).to receive(:aeon_client).and_return(aeon_client)
  end

  it 'converts an eligible former SSO account' do
    post :create, params: registration_params

    expect(aeon_client).to have_received(:update_user).with(username: visitor.email, user_data: anything) do |args|
      expect(args[:user_data].as_json).to include(authType: 'Aeon', cleared: 'No')
    end
    expect(response).to redirect_to('/')
  end

  context 'with a blocked account' do
    let(:aeon_user) do
      Aeon::User.new(username: visitor.email, email_address: visitor.email, auth_type: 'Default', cleared: 'B')
    end

    it 'does not update the account on direct submission' do
      post :create, params: registration_params

      expect(aeon_client).not_to have_received(:update_user)
      expect(response).to redirect_to('/')
    end
  end

  it 'preserves a block applied after the registration form opens' do
    get :new
    blocked_user = Aeon::User.new(username: visitor.email, auth_type: 'Default', cleared: 'B')
    allow(visitor).to receive(:aeon).and_return(blocked_user)

    post :create, params: registration_params

    expect(aeon_client).not_to have_received(:update_user)
    expect(response).to redirect_to('/')
  end

  it 'preserves staff clearance when registration is submitted again' do
    post :create, params: registration_params

    cleared_visitor = Aeon::User.new(username: visitor.email, auth_type: 'Aeon', cleared: 'Yes')
    allow(visitor).to receive(:aeon).and_return(cleared_visitor)
    post :create, params: registration_params

    expect(aeon_client).to have_received(:update_user).once
  end
end
