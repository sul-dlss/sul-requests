# frozen_string_literal: true

##
# Rails Job to submit a hold request to Folio for processing
class SendOtpJob < ApplicationJob
  queue_as :default

  # Send no code when FOLIO is down, because the email could belong to an active patron.
  retry_on FolioClient::Error, Faraday::Error, attempts: 3 do |_job, error|
    Honeybadger.notify(error)
  end

  def perform(email)
    if active_folio_patron?(email)
      UserMailer.visitor_login_unavailable(email).deliver_now
      return
    end

    user = User.visitors.find_or_create_by(email: email)

    UserMailer.otp_challenge(user, user.totp.now).deliver_now
  end

  private

  # Active FOLIO patrons must log in with their SUNet ID or library ID, not as visitors.
  def active_folio_patron?(email)
    folio_queries(email).any? { |query| folio_client.find_users(**query, active: 'true').any? }
  end

  def folio_queries(email)
    queries = [{ 'personal.email': email }]

    # The FOLIO email can differ from the email we stored, so also look up the accounts we know for this email.
    User.where(email:).find_each do |user|
      queries << { username: user.sunetid } if user.sunetid.present?
      next if user.library_id.blank?

      # The same lookups as Folio::Patron.find_by(library_id:)
      queries.push({ barcode: user.library_id }, { 'customFields.legacybarcode': user.library_id }, { externalSystemId: user.library_id })
    end

    queries
  end

  def folio_client
    @folio_client ||= FolioClient.new
  end
end
