# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CurrentUser do
  subject(:user) { described_class.new(user_attr&.stringify_keys).user_object }

  let(:user_attr) { nil }

  describe '#current_user' do
    context 'without a user in the environment' do
      let(:user_attr) { nil }

      it 'returns nil user if there is no user in the environment' do
        expect(user).to be_a User
        expect(user).not_to be_persisted
        expect(user.id).to be_nil
      end
    end

    context 'with a shibboleth user in the environment' do
      let(:user_attr) do
        {
          username: 'some-user',
          patron_key: 'some-key',
          shibboleth: true,
          ldap_attributes: {
            'displayName' => 'Some User',
            'eduPersonEntitlement' => 'ldap:group1|ldap:group2',
            'suCardNumber' => '12345987654321'
          }.merge(ldap_attributes)
        }
      end

      let(:ldap_attributes) { {} }

      it 'returns a user when there is a user in the environment' do
        expect(user).to be_a User
        expect(user.sunetid).to eq 'some-user'
      end

      it 'returns the ldap groups as an array' do
        expect(user.ldap_groups).to eq ['ldap:group1', 'ldap:group2']
      end

      it 'has the suCardNumber id from LDAP and translates it to the library_id' do
        expect(user.library_id).to eq '987654321'
        expect(user).not_to be_changed
      end

      describe 'email' do
        context 'with a mail attribute' do
          let(:ldap_attributes) { { 'mail' => 'the-email@fromldap.edu' } }

          it 'is the mail from ldap attributes' do
            expect(user.email).to eq 'the-email@fromldap.edu'
          end
        end

        context 'without a mail attribute' do
          let(:ldap_attributes) { { 'suEmailStatus' => 'active' } }

          it 'is the "SUNet@stanford.edu" when there is no mail and the suEmailStatus is active' do
            expect(user.email).to eq 'some-user@stanford.edu'
          end
        end
      end
    end

    context 'with a registered visitor user' do
      let(:user_attr) do
        {
          name: 'some-user',
          email: 'some-user@stanford.edu',
          shibboleth: false
        }
      end

      it 'returns a user with the name and email information' do
        expect(user).to be_a User
        expect(user.name).to eq 'some-user'
        expect(user.email).to eq 'some-user@stanford.edu'
      end
    end

    context 'with an OTP-authenticated visitor whose email belongs to a SUNet user' do
      let(:user_attr) do
        {
          name: 'some-user',
          email: 'some-user@stanford.edu',
          shibboleth: false,
          otp_authenticated: true
        }
      end

      before do
        allow(Settings.features).to receive(:authenticate_name_email_users).and_return(true)
        User.create!(email: 'some-user@stanford.edu', sunetid: 'some-user')
      end

      it 'returns a visitor user instead of the SUNet user' do
        expect(user).to be_name_email_user
        expect(user).not_to be_sso_user
      end
    end
  end
end
