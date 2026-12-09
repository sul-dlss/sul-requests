# frozen_string_literal: true

###
#  Controller to handle feedback from app
###
class FeedbackFormsController < ApplicationController
  def new; end

  def create
    respond_to do |format|
      format.turbo_stream do
        @errors = validation_errors
        if @errors.empty?
          FeedbackMailer.submit_feedback(params, request.remote_ip, request.host).deliver_now
        else
          render status: :unprocessable_content
        end
      end
    end
  end

  private

  def validation_errors
    errors = []
    errors << 'You must pass the reCAPTCHA challenge' unless captcha_valid?
    errors << 'An email address is required' if params[:to].blank?
    errors << 'A message is required' if params[:message].blank?
    if params[:email_address].present?
      errors << 'You have filled in a field that makes you appear as a spammer. ' \
                'Please follow the directions for the individual form fields.'
    end
    errors << 'Your message appears to be spam, and has not been sent.' if spam_url?
    errors
  end

  def captcha_valid?
    current_user.authenticated? || verify_recaptcha
  end

  def spam_url?
    [params[:user_agent], params[:viewport]].any? { |value| value.to_s.match?(%r{href=|url=|https?://}i) }
  end
end
