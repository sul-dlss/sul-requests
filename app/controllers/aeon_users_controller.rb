# frozen_string_literal: true

###
#  Controller for managing Aeon user information
###
class AeonUsersController < ApplicationController
  include AeonController

  before_action do
    authorize! :create, Aeon::User
  end

  def new; end

  def create
    register_visitor if aeon_terms_param

    redirect_to params[:referrer]
  end

  def accept_terms
    params.require(:aeon_terms)

    fill_in_or_create_user if aeon_terms_param

    redirect_back_or_to(params[:referrer])
  end

  private

  def register_visitor
    aeon_user = current_user.aeon
    return unless aeon_user.registration_required?(visitor: current_user.name_email_user?)

    if aeon_user.persisted?
      aeon_client.update_user(username: aeon_user.username, user_data:)
    else
      aeon_client.create_user(user_data:)
    end
  end

  def aeon_terms_param
    ActiveModel::Type::Boolean.new.cast(params.expect(:aeon_terms))
  end

  def fill_in_or_create_user
    aeon_user = current_user.aeon

    if aeon_user.stub?
      aeon_client.update_user(username: aeon_user.username, user_data: folio_user_data)
    elsif !aeon_user.persisted?
      aeon_client.create_user(user_data: folio_user_data)
    end
  end

  def user_data
    required_user_params = [:email_address, :address, :city, :state_or_province, :zip_code, :country, :full_name]
    optional_user_params = [:phone, :address2]

    params.require(required_user_params)
    hash_params = params.permit(required_user_params + optional_user_params).to_h
    full_name = hash_params.delete(:full_name)

    AeonClient::UserData.with_defaults.with(**hash_params, first_name: full_name, last_name: '')
  end

  def folio_user_data # rubocop:disable Metrics/MethodLength, Metrics/AbcSize
    personal_data = current_user.patron.personal_data
    primary_address = current_user.patron.primary_address
    AeonClient::UserData.with_defaults.with(
      email_address: current_user.email_address,
      sso: current_user.sso_user?,
      first_name: personal_data['firstName'],
      last_name: personal_data['lastName'],
      phone: personal_data['phone'],
      address: primary_address['addressLine1'],
      address2: primary_address['addressLine2'],
      city: primary_address['city'],
      state_or_province: primary_address['region'],
      country: primary_address['countryId'],
      zip_code: primary_address['postalCode']
    )
  end
end
