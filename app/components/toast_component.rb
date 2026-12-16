# frozen_string_literal: true

# Toast with a leading icon, styled for success by default.
class ToastComponent < ViewComponent::Base
  def initialize(background_class: 'bg-stanford-digital-green', icon_class: 'bi-check-circle-fill')
    @background_class = background_class
    @icon_class = icon_class
  end

  attr_reader :background_class, :icon_class
end
