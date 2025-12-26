import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  copy(event) {
    event.preventDefault()
    const button = event.currentTarget
    const text = button.dataset.clipboardText

    if (!text) return

    navigator.clipboard.writeText(text).then(() => {
      const originalContent = button.innerHTML
      button.innerHTML = '<i class="fas fa-check"></i>'
      button.classList.replace('btn-outline-primary', 'btn-success')
      button.disabled = true

      setTimeout(() => {
        button.innerHTML = originalContent
        button.classList.replace('btn-success', 'btn-outline-primary')
        button.disabled = false
      }, 2000)
    }).catch(err => {
      console.error('Failed to copy: ', err)
      alert('复制失败，请手动复制')
    })
  }
}
