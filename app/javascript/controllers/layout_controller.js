import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  toggleSidebar(event) {
    event.preventDefault()
    document.body.classList.toggle('sidebar-collapse')
    document.body.classList.toggle('sidebar-open')
  }

  toggleFullscreen(event) {
    event.preventDefault()
    if (!document.fullscreenElement) {
      document.documentElement.requestFullscreen()
    } else {
      if (document.exitFullscreen) {
        document.exitFullscreen()
      }
    }
  }

  previewImage(event) {
    const url = event.currentTarget.dataset.previewUrl;
    if (!url) return;

    let modalEl = document.getElementById('zenImagePreviewModal');
    if (!modalEl) {
      const html = `
        <div class="modal fade" id="zenImagePreviewModal" tabindex="-1" aria-hidden="true">
          <div class="modal-dialog modal-dialog-centered modal-xl">
            <div class="modal-content bg-transparent border-0 shadow-none">
              <div class="modal-body p-0 text-center position-relative">
                <button type="button" class="btn-close btn-close-white position-absolute" data-bs-dismiss="modal" style="top: -30px; right: 0;"></button>
                <img id="zenPreviewImg" src="" class="img-fluid rounded shadow-lg" style="max-height: 85vh; border: 4px solid white;">
              </div>
            </div>
          </div>
        </div>`;
      document.body.insertAdjacentHTML('beforeend', html);
      modalEl = document.getElementById('zenImagePreviewModal');
    }

    const img = modalEl.querySelector('#zenPreviewImg');
    img.src = url;

    const modal = new bootstrap.Modal(modalEl);
    modal.show();
  }
}