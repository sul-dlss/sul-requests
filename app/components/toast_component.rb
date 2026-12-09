# frozen_string_literal: true

# Toast with a leading icon. Pass a type (:success, :warning).
class ToastComponent < ViewComponent::Base
  def initialize(type:)
    @type = type
  end

  attr_reader :type

  def icon_class
    "bi #{AlertComponent::ICONS.fetch(type)}"
  end
end
