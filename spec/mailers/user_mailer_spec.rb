# frozen_string_literal: true

require 'rails_helper'

RSpec.describe UserMailer do
  describe '#access_code_unavailable' do
    subject(:mail) { described_class.access_code_unavailable(email: 'visitor@example.com') }

    it 'sends the requested subject to the person requesting a code' do
      expect(mail.to).to eq(['visitor@example.com'])
      expect(mail.subject).to eq('Action needed to complete your Stanford Libraries request')
    end

    it 'explains the account issue and directs the patron to Feedback' do
      expect(mail.body.decoded).to have_text('This is not something you did wrong, and we can fix it quickly.')
      expect(mail.body.decoded).to have_text('please click the Feedback link in the top right corner of the login page')
      expect(mail.body.decoded).to have_text("let us know that you didn't receive an access code.")
      expect(mail.body.decoded).to have_text("We're sorry for the inconvenience, and thank you for your patience.")
    end
  end
end
