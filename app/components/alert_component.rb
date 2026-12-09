# frozen_string_literal: true

# Alert with a leading icon. Pass a type (:info, :success, :warning).
class AlertComponent < ViewComponent::Base
  ICONS = {
    info: 'bi-info-circle-fill',
    success: 'bi-check-circle-fill',
    warning: 'bi-exclamation-triangle-fill',
    danger: 'bi-exclamation-triangle-fill'
  }.freeze

  ALERTS = {
    info: 'alert-info',
    success: 'alert-success',
    warning: 'alert-warning',
    danger: 'alert-danger'
  }.freeze

  # rubocop:disable-next Metrics/ParameterLists
  def initialize(type:, dismissable: false, classes: [], icon_classes: [], with_icon: true, dismiss_key: nil, role: 'alert')
    @type = type
    @role = role
    @dismissable = dismissable
    @classes = Array(classes)
    @icon_classes = Array(icon_classes)
    @with_icon = with_icon
    @dismiss_key = dismiss_key
  end

  attr_reader :type, :role, :with_icon, :dismiss_key

  def dismissable?
    @dismissable
  end

  def classes
    alert_classes + @classes
  end

  def icon_class
    "bi #{ICONS.fetch(type)} #{@icon_classes&.join(' ')}"
  end

  def alert_classes
    ['alert', ALERTS.fetch(type).to_s]
  end

  def aria_label
    "#{type.to_s.capitalize} icon"
  end
end
