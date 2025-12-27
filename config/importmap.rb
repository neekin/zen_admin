pin "zen_admin/application", to: "zen_admin/application.js"
pin "@hotwired/turbo-rails", to: "turbo.min.js", preload: true
pin "@hotwired/stimulus", to: "stimulus.min.js", preload: true
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js", preload: true
pin "trix"
pin "@rails/actiontext", to: "actiontext.esm.js"
pin "@rails/activestorage", to: "activestorage.esm.js"

# Use absolute path to pin controllers from the engine
pin_all_from ZenAdmin::Engine.root.join("app/javascript/controllers"), under: "controllers"
