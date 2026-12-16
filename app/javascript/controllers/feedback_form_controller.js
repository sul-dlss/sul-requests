import { Controller } from "@hotwired/stimulus"
import { Modal } from "bootstrap"

export default class extends Controller {
  static targets = ["userAgent", "viewport", "errors", "networkError"]

  connect() {
    this.userAgentTarget.value = navigator.userAgent
    this.viewportTarget.value = `width:${window.innerWidth} height:${window.innerHeight}`
  }

  hideModal() {
    Modal.getInstance(this.element)?.hide()
  }

  submitEnd(event) {
    if (event.detail.error) {
      this.errorsTarget.replaceChildren(this.networkErrorTarget.content.cloneNode(true))
    }
    if (event.detail.success) event.target.reset()
    this.resetRecaptcha(event.target)
  }

  // A reCAPTCHA response is good for one submission only, so reset the widget after each send.
  // The login form can have its own widget on the same page. grecaptcha.reset() picks a widget by number,
  // and the widgets are numbered in the order they appear on the page.
  resetRecaptcha(form) {
    const widget = form.querySelector(".g-recaptcha")
    if (!widget) return

    window.grecaptcha?.reset?.([...document.querySelectorAll(".g-recaptcha")].indexOf(widget))
  }
}
