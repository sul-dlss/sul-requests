# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SendOtpJob do
  let(:email) { 'test@localhost' }
  let(:folio_client) { instance_double(FolioClient, find_users: []) }
  let(:help_subject) { 'Action needed to complete your Stanford Libraries request' }
  let(:help_notification) { 'Visitor access code withheld; account help email sent' }

  before do
    allow(FolioClient).to receive(:new).and_return(folio_client)
    allow(Honeybadger).to receive(:notify)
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
      expect(Honeybadger).not_to have_received(:notify)
    end
  end

  context 'with a SUNet user' do
    before { User.create!(email:, sunetid: 'jdoe') }

    it 'does not raise an error that would retry the job' do
      expect { described_class.perform_now(email) }.not_to raise_error
    end

    it 'does not send an OTP challenge email' do
      expect { described_class.perform_now(email) }.not_to send_email(subject: 'Your one-time code')
    end

    it 'sends the help email without needing FOLIO' do
      expect { described_class.perform_now(email) }.to send_email(to: email, subject: help_subject)
      expect(folio_client).not_to have_received(:find_users)
      expect(Honeybadger).to have_received(:notify).with(help_notification).once
    end

    it 'recognizes the local account regardless of email capitalization' do
      expect { described_class.perform_now(email.upcase) }.to send_email(to: email.upcase, subject: help_subject)
    end
  end

  context 'with a library ID user' do
    before { User.create!(email:, library_id: '12345') }

    it 'sends the help email instead of a code' do
      expect { described_class.perform_now(email) }.to send_email(to: email, subject: help_subject)
      expect(User.find_by(email:).otp_secret).to be_nil
      expect(Honeybadger).to have_received(:notify).with(help_notification).once
    end
  end

  context 'with both a visitor and a library ID user at the same email' do
    before do
      User.create!(email:)
      User.create!(email:, library_id: '12345')
    end

    it 'sends the help email' do
      expect { described_class.perform_now(email) }.to send_email(to: email, subject: help_subject)
      expect(Honeybadger).to have_received(:notify).with(help_notification).once
    end
  end

  context 'with both a visitor and a SUNet user at the same email' do
    before do
      User.create!(email:)
      User.create!(email:, sunetid: 'jdoe')
    end

    it 'sends the help email' do
      expect { described_class.perform_now(email) }.to send_email(to: email, subject: help_subject)
    end
  end

  context 'with an active FOLIO account but no local authenticated user' do
    before do
      allow(folio_client).to receive(:find_users).with('personal.email': email, active: 'true').and_return([{ 'active' => true }])
    end

    it 'sends the help email instead of creating a visitor account' do
      expect { described_class.perform_now(email) }.to send_email(to: email, subject: help_subject)
      expect(User.where(email:)).not_to exist
      expect(Honeybadger).to have_received(:notify).with(help_notification).once
    end
  end

  context 'when FOLIO cannot be reached' do
    before do
      allow(folio_client).to receive(:find_users).and_raise(FolioClient::Error)
    end

    it 'retries without sending a code or creating a user' do
      expect { described_class.perform_now(email) }.not_to send_email
      expect(described_class).to have_been_enqueued.with(email)
      expect(User.where(email:)).not_to exist
    end
  end
end
