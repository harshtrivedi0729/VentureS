# Pin npm packages by running ./bin/importmap

pin "application"
pin_all_from "app/javascript/core", under: "core", to: "core"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin "@popperjs/core", to: "@popperjs--core.js" # @2.11.8
pin "jquery" # @3.7.1
pin "bootstrap" # @5.3.3
pin "datatables.net" # @2.2.2
pin "datatables.net-bs5" # @2.2.2
