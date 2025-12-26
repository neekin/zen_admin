import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox", "selectAll", "actionButton"]

  connect() {
    this.updateButtonState()
  }

  toggleAll() {
    const isChecked = this.selectAllTarget.checked
    this.checkboxTargets.forEach(checkbox => {
      checkbox.checked = isChecked
    })
    this.updateButtonState()
  }

  toggle() {
    const allChecked = this.checkboxTargets.every(checkbox => checkbox.checked)
    this.selectAllTarget.checked = allChecked
    this.updateButtonState()
  }

  updateButtonState() {
    const anyChecked = this.checkboxTargets.some(checkbox => checkbox.checked)
    this.actionButtonTargets.forEach(button => {
      button.disabled = !anyChecked
    })
  }

  submit(event) {
    const button = event.currentTarget
    const actionName = button.dataset.actionName
    const confirmMessage = button.dataset.confirm
    const customUrl = button.dataset.url
    const count = this.checkboxTargets.filter(c => c.checked).length

    if (confirmMessage && !confirm(confirmMessage.replace("{count}", count))) {
      return
    }

    const form = document.getElementById('bulk_action_form')
    const input = document.getElementById('bulk_operation_input')
    
    if (form && input) {
      // 如果有自定义 URL，则修改表单提交地址
      if (customUrl) {
        form.action = customUrl
      }
      
      input.value = actionName
      form.requestSubmit()
    }
  }
}
