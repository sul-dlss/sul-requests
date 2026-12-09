# frozen_string_literal: true

module Feedback
  # Renders the standalone feedback form
  class StandaloneComponent < ViewComponent::Base
    def initialize(reporting_url:)
      @reporting_url = reporting_url
    end

    attr_reader :reporting_url
  end
end
