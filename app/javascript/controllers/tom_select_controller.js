import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.init();
  }

  init() {
    // 关键：检查全局变量是否存在
    if (typeof TomSelect === 'undefined') {
      console.warn("TomSelect not ready, retrying...");
      setTimeout(() => this.init(), 50);
      return;
    }

    // 初始化 TomSelect
    this.select = new TomSelect(this.element, {
      plugins: ['remove_button'],
      placeholder: '请选择...',
      allowEmptyOption: true,
      maxItems: null,
      hidePlaceholder: true,
      onInitialize: function() {
        // 样式微调
        this.wrapper.classList.add('zen-ts-wrapper');
      }
    });
  }

  disconnect() {
    if (this.select) {
      this.select.destroy();
    }
  }
}
