import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.modal = new bootstrap.Modal(this.element, {
      keyboard: false,
      backdrop: 'static'
    })
    this.modal.show()
  }

  disconnect() {
    if (this.modal) {
      this.modal.hide()
    }
  }

  close(event) {
    if (event) event.preventDefault()
    this.modal.hide()
    // Optional: Remove the modal content or frame src
    // this.element.remove() 
  }
  
  // Called when form submission is successful
  submitEnd(event) {
    if (event.detail.success) {
      this.modal.hide()
    }
  }
}
