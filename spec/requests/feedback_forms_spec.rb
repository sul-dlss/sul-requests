# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'FeedbackForm', type: :feature do
  let(:user) { create(:sso_user) }

  context 'when not logged in' do
    it 'keeps the visitor and feedback Name fields distinct' do
      visit root_path

      expect(page).to have_field(id: 'name', count: 1, visible: :all)
      expect(page).to have_field('Name', id: 'feedback_name', visible: :all)
    end

    it 'reCAPTCHA challenge is present' do
      visit feedback_form_path
      expect(page).to have_css '.requests-captcha'
    end
  end

  context 'without js' do
    before do
      stub_current_user(user)
    end

    it 'reCAPTCHA challenge is NOT present' do
      visit feedback_form_path

      expect(page).to have_text 'Send feedback'
      expect(page).to have_no_css '.requests-captcha'
      expect(page).to have_no_text 'Reporting from'
    end
  end

  context 'when opening the feedback modal from the header', :js do
    before { stub_current_user(user) }

    it 'opens the modal when the header Feedback link is clicked' do
      visit root_path
      click_on 'Feedback'
      expect(page).to have_css('#feedback-form.modal.show', visible: :visible)
      expect(page).to have_css('.modal-title', text: 'Send feedback')
    end

    # TODO_SW_2024: Wait for page after homepage to be created to add
    # it 'feedback form should be shown filled out and submitted' do
    #   visit new_patron_request_path({'instance_hrid' => '1234', 'origin_location_code' => 'SAL3'})
    #   click_on 'Feedback'
    #   expect(page).to have_css('#feedback-form', visible: :visible)
    #   expect(page).to have_link 'Cancel'
    #   within 'form.feedback-form' do
    #     fill_in('message', with: 'This is only a test')
    #     fill_in('name', with: 'Ronald McDonald')
    #     fill_in('to', with: 'test@kittenz.eu')
    #     click_on 'Send'
    #   end
    #   puts page.inspect
    #   expect(page).to have_css('div.alert-success', text: 'Thank you! Your feedback has been sent.')
    # end
  end
end
