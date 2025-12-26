import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["treeview"]

  get storageKey() {
    return `zen_admin_menu_group_${this.element.textContent.trim().split('\n')[0].trim()}`
  }

  connect() {
    // Check if any child link is active, if so, expand the group
    const hasActiveChild = !!this.element.querySelector('.nav-link.active')
    const isSavedOpen = localStorage.getItem(this.storageKey) === 'open'

    if (hasActiveChild || isSavedOpen) {
      this.open()
    }
  }

  toggle(event) {
    event.preventDefault()
    if (this.element.classList.contains("menu-open")) {
      this.close()
    } else {
      this.open()
    }
  }

  open() {
    this.element.classList.add("menu-is-opening", "menu-open")
    this.treeviewTarget.style.display = "block"
    localStorage.setItem(this.storageKey, 'open')
  }

  close() {
    this.element.classList.remove("menu-is-opening", "menu-open")
    this.treeviewTarget.style.display = "none"
    localStorage.removeItem(this.storageKey)
  }
}
