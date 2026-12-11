# frozen_string_literal: true

##
# Rails Job to submit a hold request to Folio for processing
class SendOtpJob < ApplicationJob
  queue_as :default

  retry_on FolioClient::Error, Faraday::Error, attempts: 3 do |_job, error|
    Honeybadger.notify(error)
  end

  def perform(email)
    if authenticated_user?(email:) || active_folio_patron?(email:)
      UserMailer.access_code_unavailable(email:).deliver_now
      Honeybadger.notify('Visitor access code withheld; account help email sent')
      return
    end

    user = User.find_or_create_by(email: email)
    UserMailer.otp_challenge(user, user.totp.now).deliver_now
  end

  private

  def authenticated_user?(email:)
    User.where('LOWER(email) = ?', email.downcase).any? do |user|
      user.sunetid.present? || user.library_id.present?
    end
  end

  def active_folio_patron?(email:)
    FolioClient.new.find_users('personal.email': email, active: 'true').any?
  end
end
