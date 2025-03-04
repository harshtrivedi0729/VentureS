document.addEventListener("DOMContentLoaded", function() {
  if (document.getElementById("contracts-table")) {
    $("#contracts-table").DataTable({
      responsive: true,
      autoWidth: false,
      paging: true,
      searching: true,
      ordering: true
    });
  }
});


document.addEventListener("DOMContentLoaded", function() {
  if ($("#invoices-table").length) {
    $("#invoices-table").DataTable({
      responsive: true,
      autoWidth: false,
      paging: true,
      searching: true,
      ordering: true
    });
  }
});
