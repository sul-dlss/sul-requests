# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Creating new accounts for patrons', :js do
  use_stub_aeon_client

  before do
    allow(EadClient).to receive(:fetch).and_return(Ead::Document.new(eadxml, url: 'whatever'))
  end

  let(:eadxml) do
    Nokogiri::XML(File.read('spec/fixtures/sc0097.xml')).tap(&:remove_namespaces!)
  end

  context 'with an SSO user' do
    let(:user) { create(:sso_user) }
    let(:current_user) { CurrentUser.new(username: user.sunetid, patron_key: user.patron_key, shibboleth: true, ldap_attributes: {}) }

    let(:patron) { build(:patron) }

    before do
      allow(Folio::Patron).to receive(:find_by).with(patron_key: user.patron_key).and_return(patron)
      login_as(current_user)
    end

    it 'renders the Aeon terms and conditions' do
      visit new_archives_request_path(value: 'http://example.com/ead.xml')

      expect(page).to have_text('Terms')
      check('I agree to these terms')

      expect(page).to have_button('Continue', disabled: false)
      click_button 'Continue'

      expect(page).to have_text('New request')
    end

    it 'disables the Continue button until the terms are accepted' do
      visit new_archives_request_path(value: 'http://example.com/ead.xml')

      expect(page).to have_button('Continue', disabled: true)

      check('I agree to these terms')

      expect(page).to have_button('Continue', disabled: false)
    end

    context 'with a stub Aeon account' do
      before do
        StubAeonClient::User.create(username: user.email_address, authType: 'Default', cleared: 'NEW')
      end

      it 'fills in and clears the existing account when the terms are accepted' do
        visit new_archives_request_path(value: 'http://example.com/ead.xml')

        check('I agree to these terms')

        expect do
          click_button 'Continue'
          expect(page).to have_text('New request')
        end.not_to change(StubAeonClient::User, :count)

        expect(StubAeonClient::User.find_by(username: user.email_address)).to have_attributes(
          eMailAddress: user.email_address,
          firstName: patron.personal_data['firstName'],
          cleared: 'Yes'
        )
      end
    end

    context 'with a blocked stub Aeon account' do
      before do
        StubAeonClient::User.create(username: user.email_address, authType: 'Default', cleared: 'B')
      end

      it 'does not render the Aeon terms' do
        visit new_archives_request_path(value: 'http://example.com/ead.xml')

        expect(page).to have_text('New request')
        expect(page).to have_no_text('I agree to these terms')
      end
    end

    context 'with a filled-in Aeon account' do
      before do
        StubAeonClient::User.create(username: user.email_address, authType: 'Default', eMailAddress: user.email_address, cleared: 'NEW')
      end

      it 'does not render the Aeon terms' do
        visit new_archives_request_path(value: 'http://example.com/ead.xml')

        expect(page).to have_text('New request')
        expect(page).to have_no_text('I agree to these terms')
      end
    end
  end

  context 'with an SSO user without a FOLIO account' do
    let(:user) { create(:sso_user) }
    let(:current_user) { CurrentUser.new(username: user.sunetid, patron_key: user.patron_key, shibboleth: true, ldap_attributes: {}) }

    before do
      allow(Folio::Patron).to receive(:find_by).with(patron_key: user.patron_key).and_return(nil)
      login_as(current_user)
    end

    it 'creates an Aeon account when the terms are accepted' do
      visit new_archives_request_path(value: 'http://example.com/ead.xml')

      check('I agree to these terms')

      expect do
        click_button 'Continue'
        expect(page).to have_text('New request')
      end.to change(StubAeonClient::User, :count).by(1)

      expect(StubAeonClient::User.last).to have_attributes(username: user.email, authType: 'Default', cleared: 'Yes')
    end
  end

  context 'with a name/email user that has an SSO Aeon account' do
    let(:email) { 'former@stanford.edu' }

    before do
      login_as(CurrentUser.new(name: 'Former User', email:, otp_authenticated: true))
    end

    context 'when the Aeon account is cleared' do
      before do
        StubAeonClient::User.create(username: email, authType: 'Default', eMailAddress: email, cleared: 'Yes',
                                    firstName: 'Former', lastName: 'User')
      end

      it 'makes the user accept the terms again and revokes their clearance' do
        visit new_archives_request_path(value: 'http://example.com/ead.xml')

        expect(page).to have_text('Account information')
        fill_in 'Address', with: '560 Escondido Mall'
        fill_in 'City', with: 'Stanford'
        fill_in 'State or province', with: 'CA'
        fill_in 'Zip code', with: '94305'
        fill_in 'Country', with: 'USA'

        click_button 'Continue'
        check('I agree to these terms')

        expect do
          click_button 'Submit'
          expect(page).to have_text('New request')
        end.not_to change(StubAeonClient::User, :count)

        expect(StubAeonClient::User.find_by(username: email)).to have_attributes(
          authType: 'Aeon', cleared: 'No', firstName: 'Former User', lastName: ''
        )
      end
    end

    context 'when the Aeon account is not cleared' do
      before do
        StubAeonClient::User.create(username: email, authType: 'Default', eMailAddress: email, cleared: 'No')
      end

      it 'makes the user accept the terms again' do
        visit new_archives_request_path(value: 'http://example.com/ead.xml')

        expect(page).to have_text('Account information')
      end
    end

    context 'when the Aeon account is blocked' do
      before do
        StubAeonClient::User.create(username: email, authType: 'Default', eMailAddress: email, cleared: 'B')
      end

      it 'does not render the Aeon terms' do
        visit new_archives_request_path(value: 'http://example.com/ead.xml')

        expect(page).to have_text('New request')
        expect(page).to have_no_text('I agree to these terms')
      end
    end
  end

  context 'with a name/email user' do
    let(:user) { nil }
    let(:current_user) { nil }

    it 'makes the user provide all the information needed to create an Aeon user' do # rubocop:disable RSpec/ExampleLength
      visit new_archives_request_path(value: 'http://example.com/ead.xml')

      find('summary', text: 'Proceed as visitor').click
      fill_in 'Name', with: 'Test User'
      fill_in 'Email', with: 'test@localhost'

      expect do
        click_button 'Continue'
        expect(page).to have_text('Verify email address')
      end.to enqueue_job(SendOtpJob).with('test@localhost')

      6.times do |i|
        fill_in "Digit #{i + 1}", with: '0'
      end
      click_button 'Continue'

      expect(page).to have_text('Account information')
      expect(page).to have_field('Name', with: 'Test User')
      expect(page).to have_field('Email address', with: 'test@localhost')
      fill_in 'Phone', with: '1234552'
      fill_in 'Address', with: '560 Escondido Mall'
      fill_in 'City', with: 'Stanford'
      fill_in 'State or province', with: 'CA'
      fill_in 'Zip code', with: '94305'
      fill_in 'Country', with: 'USA'

      click_button 'Continue'
      check('I agree to these terms')

      expect do
        click_button 'Submit'
        expect(page).to have_text('New request')
      end.to change(StubAeonClient::User, :count).by(1)

      expect(StubAeonClient::User.last).to have_attributes(
        username: 'test@localhost',
        cleared: 'No',
        firstName: 'Test User',
        address: '560 Escondido Mall',
        city: 'Stanford',
        state: 'CA',
        country: 'USA',
        zip: '94305',
        phone: '1234552'
      )
    end
  end
end
