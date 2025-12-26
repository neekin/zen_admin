import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["element"]
  
  connect() {
    // Auto-hide after 3 seconds
    setTimeout(() => {
      if (this.hasElementTarget) {
        $(this.elementTarget).alert('close') // Use Bootstrap's alert close if jQuery available, or custom
      }
    }, 3000)
  }
}
