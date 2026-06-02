import { Controller } from "@hotwired/stimulus"

// Reveals the "my material isn't listed" free-text fields and keeps them
// mutually exclusive with the catalogue dropdown. Progressive enhancement:
// with no JS the fields are simply visible and server validation is the guard.
export default class extends Controller {
  static targets = ["select", "toggle", "fields"]

  connect() {
    this.update()
  }

  update() {
    const unlisted = this.toggleTarget.checked
    this.fieldsTarget.hidden = !unlisted
    this.selectTarget.disabled = unlisted

    if (unlisted) {
      this.selectTarget.value = ""
    } else {
      this.fieldsTarget.querySelectorAll("input").forEach((input) => { input.value = "" })
    }
  }
}
