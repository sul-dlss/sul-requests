# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SendOtpJob do
  let(:email) { 'test@localhost' }
  let(:folio_client) { instance_double(FolioClient, find_users: []) }

  before do
    allow(FolioClient).to receive(:new).and_return(folio_client)
  end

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

  context 'with a SUNet user that has the same email and an inactive FOLIO account' do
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

  context 'with a SUNet user that has the same email and an active FOLIO account' do
    before do
      User.create!(email:, sunetid: 'jdoe')
      allow(folio_client).to receive(:find_users).with(username: 'jdoe', active: 'true').and_return([{ 'active' => true }])
    end

    it 'sends no code and asks the user to log in with their account' do
      expect { described_class.perform_now(email) }.to send_email(to: email, subject: 'Log in with your Stanford account')
      expect(User.visitors.where(email:)).not_to exist
    end
  end

  context 'with a library ID user that has the same email and an active FOLIO account' do
    before do
      User.create!(email:, library_id: '12345')
      allow(folio_client).to receive(:find_users).with(barcode: '12345', active: 'true').and_return([{ 'active' => true }])
    end

    it 'sends no code' do
      expect { described_class.perform_now(email) }.not_to send_email(subject: 'Your one-time code')
    end
  end

  context 'with a library ID user that has the same email and an inactive FOLIO account' do
    before do
      User.create!(email:, library_id: '12345')
    end

    it 'creates a separate visitor user' do
      expect { described_class.perform_now(email) }.to change(User, :count).by(1)
    end
  end

  context 'with an active FOLIO account that has the email but no local user' do
    before do
      allow(folio_client).to receive(:find_users).with('personal.email': email, active: 'true').and_return([{ 'active' => true }])
    end

    it 'sends no code' do
      expect { described_class.perform_now(email) }.not_to send_email(subject: 'Your one-time code')
    end
  end

  context 'when FOLIO cannot be reached' do
    before do
      allow(folio_client).to receive(:find_users).and_raise(FolioClient::Error)
    end

    it 'sends no email and retries the job' do
      expect { described_class.perform_now(email) }.not_to send_email
      expect(described_class).to have_been_enqueued.with(email)
    end
  end
end
