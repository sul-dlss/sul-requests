# frozen_string_literal: true

###
#  User class for authenticating via SSO
###
class User < ApplicationRecord
  validates :sunetid, uniqueness: true, allow_blank: true

  has_many :patron_requests, dependent: :nullify

  # A visitor can have the same email as an expired SSO or library ID user, so visitor lookups by email must skip those users.
  scope :visitors, -> { where(sunetid: [nil, ''], library_id: [nil, '']) }

  attr_writer :ldap_group_string, :affiliation, :otp_authenticated
  attr_accessor :ip_address, :patron_key

  def proxy?
    patron&.proxy?
  end

  def sponsor?
    patron&.sponsor?
  end

  def to_email_string
    if name.present?
      "#{name} (#{email_address})"
    else
      email_address
    end
  end

  def sucard_number=(card_number)
    return if card_number.blank?

    self.library_id = card_number[/\d{5}(\d+)/, 1]
  end

  # Prefer the patron id from the ILS, but fall back to the library ID as-provided
  # so that the system can function when the ILS is offline
  def barcode
    patron&.library_id || library_id
  end

  # Prefer the patron information from the ILS, but fall back to the univ ID
  # so that the system can function when the ILS is offline
  def university_id
    patron&.university_id || univ_id
  end

  # This turns nil into '', so a query for users without a library ID must match both nil and ''.
  def library_id=(library_id)
    super(library_id.to_s.upcase)
  end

  def email_address
    if sso_user? && !email
      # Fallback for users who were created before we started
      # setting the email attribute for SSO users from LDAP
      notify_honeybadger_of_missing_sso_email!
      "#{sunetid}@stanford.edu"
    elsif library_id_user?
      email_from_folio
    else
      email
    end
  end

  def sso_user?
    sunetid.present?
  end

  def library_id_user?
    return false if sso_user?

    library_id.present?
  end

  def name_email_user?
    return false if sso_user? || library_id_user?

    name.present? && email.present?
  end

  def super_admin?
    admin_groups = Settings.super_admin_groups || []
    ldap_groups.intersect?(admin_groups)
  end

  def site_admin?
    admin_groups = Settings.site_admin_groups || []
    ldap_groups.intersect?(admin_groups)
  end

  def ldap_groups
    (@ldap_group_string || '').split(/[|;]/)
  end

  def affiliation
    (@affiliation || '').split(/[|;]/)
  end

  def authenticated?
    sso_user? || (library_id_user? && email_from_folio.present?) || @otp_authenticated.present?
  end

  def student_type
    (super || '').split(/[|;]/)
  end

  def email_from_folio
    self.email ||= (patron.email if library_id_user? && patron.present?)
  end

  def aeon
    return @aeon if defined?(@aeon)

    return @aeon = Aeon::NullUser.new(username: email_address, auth_type: 'Default') if email_address.blank?

    @aeon = Aeon::User.find_by(email_address:)
  rescue AeonClient::NotFoundError
    @aeon = Aeon::NullUser.new(username: email_address, auth_type: 'Default')
  end

  def patron
    @patron ||= begin
      folio_patron = if patron_key.present?
                       Folio::Patron.find_by(patron_key:)
                     elsif sso_user?
                       Folio::Patron.find_by(sunetid:)
                     elsif library_id_user?
                       Folio::Patron.find_by(library_id:)
                     end
      folio_patron || placeholder_patron
    end
  end

  def totp
    @totp ||= begin
      update(otp_secret: ROTP::Base32.random_base32) if otp_secret.blank?
      ROTP::TOTP.new(otp_secret, issuer: 'Stanford Libraries Requests')
    end
  end

  private

  def placeholder_patron
    @placeholder_patron ||= Folio::NullPatron.new(self)
  end

  def notify_honeybadger_of_missing_sso_email!
    return unless new_record?

    Honeybadger.notify(
      "SSO User being created without an email address. Using #{sunetid}@stanford.edu instead."
    )
  end
end
