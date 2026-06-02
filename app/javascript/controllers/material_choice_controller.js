import { Controller } from "@hotwired/stimulus"

// Shows the free-text material fields when "Other" is chosen in the dropdown,
// and clears them otherwise. With no JS the fields stay visible and the server
// validation is the guard.
export default class extends Controller {
  static targets = ["select", "fields"]
  static values = { other: String }

  connect() {
    this.update()
  }

  update() {
    const unlisted = this.selectTarget.value === this.otherValue
    this.fieldsTarget.hidden = !unlisted

    if (!unlisted) {
      this.fieldsTarget.querySelectorAll("input").forEach((input) => { input.value = "" })
    }
  }
}
