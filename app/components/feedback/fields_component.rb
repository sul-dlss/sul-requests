# frozen_string_literal: true

module Feedback
  # Renders the shared feedback fields and reCAPTCHA
  class FieldsComponent < ViewComponent::Base
    def initialize(form:, reporting_url:)
      @form = form
      @reporting_url = reporting_url
    end

    attr_reader :form, :reporting_url
  end
end
