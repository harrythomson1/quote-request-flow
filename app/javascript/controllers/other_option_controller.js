import { Controller } from "@hotwired/stimulus"

// Reveals a set of free-text fields when a <select> is set to its "other"
// sentinel value, and clears them otherwise. Shared by the "Other (not listed)"
// option on both the material and supplier dropdowns. With no JS the fields
// stay visible and the server validation is the guard.
export default class extends Controller {
  static targets = ["select", "fields"]
  static values = { sentinel: String }

  connect() {
    this.update()
  }

  update() {
    const showFields = this.selectTarget.value === this.sentinelValue
    this.fieldsTarget.hidden = !showFields

    if (!showFields) {
      this.fieldsTarget.querySelectorAll("input").forEach((input) => { input.value = "" })
    }
  }
}
