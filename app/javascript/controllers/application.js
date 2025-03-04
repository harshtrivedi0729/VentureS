import { Application } from "@hotwired/stimulus"

const application = Application.start()

// Configure Stimulus development experience
application.debug = false
window.Stimulus   = application

document.addEventListener("DOMContentLoaded", function() {
  document.body.style.overflow = "hidden";
  document.documentElement.style.overflow = "hidden";
});


export { application }

import "bootstrap"

