document.addEventListener("DOMContentLoaded", function () {
  function initializeDataTable(tableId) {
    var table = $("#" + tableId);
    if (table.length) {
      if ($.fn.DataTable.isDataTable(table)) {
        table.DataTable().destroy(); // Destroy existing instance before reinitializing
      }

      table.DataTable({
        responsive: true,
        autoWidth: false,
        paging: true,
        searching: true,
        ordering: true,
        pageLength: 10, // Max 10 rows per page
        lengthChange: false, // Hide 'Show X entries' dropdown
        language: {
          url: $("html").attr("lang") === "ja"
            ? "//cdn.datatables.net/plug-ins/1.13.4/i18n/ja.json"
            : "//cdn.datatables.net/plug-ins/1.13.4/i18n/en-GB.json"
        }
      });
    }
  }

  // Apply DataTables to specific tables
  initializeDataTable("usersTable");
  initializeDataTable("contracts-table");
  initializeDataTable("invoices-table");
  initializeDataTable("formsTable"); 
});