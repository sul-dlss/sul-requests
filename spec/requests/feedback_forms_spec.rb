# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'FeedbackForm', type: :feature do
  let(:user) { create(:sso_user) }

  context 'when not logged in' do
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

    it 'closes the modal and shows a toast after the feedback is sent' do
      visit root_path
      click_on 'Feedback'
      within '#feedback-form' do
        fill_in 'Email', with: 'test@example.com'
        fill_in 'Message', with: 'This is only a test'
        click_on 'Submit'
      end

      expect(page).to have_css('.toast', text: "Thank you!\nYour feedback has been sent.")
      expect(page).to have_no_css('#feedback-form', visible: :visible)
      expect(ActionMailer::Base.deliveries.last.body).to include('This is only a test')
    end

    it 'shows the toast in the original tab and closes the new tab' do
      visit root_path
      click_on 'Feedback'
      feedback_window = window_opened_by { click_on 'Open form in new tab' }
      expect(page).to have_no_css('#feedback-form', visible: :visible)

      within_window feedback_window do
        expect(page).to have_text('Reporting from:')
        expect(page).to have_text('http://127.0.0.1')
        fill_in 'Email', with: 'test@example.com'
        fill_in 'Message', with: 'This is only a test'
        click_on 'Submit'
      end

      expect(page).to have_css('.toast', text: 'Your feedback has been sent.')
      expect(feedback_window).to be_closed
    end
  end

  context 'when sending feedback from the feedback page', :js do
    before { stub_current_user(user) }

    it 'replaces the form with a confirmation' do
      visit feedback_form_path
      fill_in 'Email', with: 'test@example.com'
      fill_in 'Message', with: 'This is only a test'
      click_on 'Submit'

      expect(page).to have_css('.alert', text: 'Your feedback has been sent.')
      expect(page).to have_no_field('Message')
      expect(page).to have_no_css('.toast')
    end
  end
end
