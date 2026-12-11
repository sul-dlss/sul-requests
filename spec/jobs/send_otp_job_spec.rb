# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SendOtpJob do
  let(:email) { 'test@localhost' }

  context 'with a new user' do
    it 'creates a new user if necessary' do
      expect { described_class.perform_now('test+2@localhost') }.to change(User, :count).by(1)
    end
  end

  context 'with an existing user' do
    let!(:user) { User.create!(email:) }

    it 'reuses existing users' do
      expect { described_class.perform_now(email) }.not_to change(User, :count)
    end

    it 'sends an OTP challenge email' do
      expect do
        described_class.perform_now(email)
      end.to send_email(to: email, subject: 'Your one-time code')

      expect(ActionMailer::Base.deliveries.last.body).to match(%r{<strong>\d{6}</strong>})

      code = ActionMailer::Base.deliveries.last.body.raw_source.match(%r{<strong>(\d{6})</strong>})[1]
      expect(user.reload.totp.verify(code)).to be_truthy
    end
  end

  context 'with a SUNet user that has the same email' do
    let!(:sso_user) { User.create!(email:, sunetid: 'jdoe') }

    it 'sends the OTP challenge for a separate visitor user' do
      expect do
        described_class.perform_now(email)
      end.to send_email(to: email, subject: 'Your one-time code')

      code = ActionMailer::Base.deliveries.last.body.raw_source.match(%r{<strong>(\d{6})</strong>})[1]
      expect(User.visitors.find_by(email:).totp.verify(code)).to be_truthy
      expect(sso_user.reload.otp_secret).to be_nil
    end
  end

  context 'with a library ID user that has the same email' do
    before { User.create!(email:, library_id: '12345') }

    it 'creates a separate visitor user' do
      expect { described_class.perform_now(email) }.to change(User, :count).by(1)
    end
  end
end
