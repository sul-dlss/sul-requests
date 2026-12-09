# frozen_string_literal: true

###
#  Controller to handle feedback from app
###
class FeedbackFormsController < ApplicationController
  helper_method :errors

  def new; end

  def create
    respond_to do |format|
      format.turbo_stream do
        if valid?
          FeedbackMailer.submit_feedback(params, request.remote_ip, request.host).deliver_now
        else
          render status: :unprocessable_content
        end
      end
    end
  end

  protected

  def url_regex
    %r/.*href=.*|.*url=.*|.*https?:\/{2}.*/i
  end

  def errors
    @errors ||= validation_errors
  end

  # rubocop:disable Metrics/AbcSize
  def validation_errors
    errors = []
    errors << 'You must pass the reCAPTCHA challenge' if !current_user.authenticated? && !verify_recaptcha
    errors << 'A message is required' if params[:message].blank?
    if params[:email_address].present?
      errors << 'You have filled in a field that makes you appear as a spammer.' \
                'Please follow the directions for the individual form fields.'
    end
    if params[:user_agent].to_s =~ url_regex || params[:viewport].to_s =~ url_regex
      errors << 'Your message appears to be spam, and has not been sent.'
    end
    errors
  end

  # rubocop:enable Metrics/AbcSize
  def valid?
    errors.empty?
  end
end
