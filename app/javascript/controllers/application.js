import { Application } from "@hotwired/stimulus"

const application = Application.start()

// Configure Stimulus development experience
application.debug = false
window.Stimulus   = application

document.addEventListener("DOMContentLoaded", function() {
  document.body.style.overflow = "hidden";
  document.documentElement.style.overflow = "hidden";
});

document.addEventListener("DOMContentLoaded", function() {
  $('#invoices-table').DataTable({
    paging: true,      // Enable pagination
    searching: true,   // Enable search
    ordering: true,    // Enable sorting
    info: true,        // Show info (e.g., "Showing 1 to 10 of 50 entries")
    lengthMenu: [10, 25, 50, 100], // Dropdown for entries per page
    columnDefs: [
      { orderable: false, targets: -1 } // Disable sorting for the "Actions" column
    ]
  });
});

export { application }

import "bootstrap"
import './datatables';
import 'datatables.net-bs5';
import 'datatables.net-bs5/css/dataTables.bootstrap5.min.css';


