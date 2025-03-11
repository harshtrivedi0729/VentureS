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

$(document).ready(function() {
  var lang = "<%= I18n.locale %>"; // Detect current locale
  var dataTableLangUrl = lang === "ja" ? "//cdn.datatables.net/plug-ins/1.13.4/i18n/ja.json" : "//cdn.datatables.net/plug-ins/1.13.4/i18n/en-GB.json";

  $("#usersTable").DataTable({
    responsive: true,
    paging: true,
    searching: true,
    ordering: true,
    autoWidth: false,
    lengthMenu: [
      [10, 25, 50, -1],
      [10, 25, 50, "<%= t('datatable.all') %>"]
    ],
    language: {
      url: dataTableLangUrl
    }
  });
});

$(document).ready(function () {
  var lang = $('html').attr('lang'); // Detect current language
  var dataTableLangUrl = lang === "ja" ? "//cdn.datatables.net/plug-ins/1.13.4/i18n/ja.json" : "//cdn.datatables.net/plug-ins/1.13.4/i18n/en-GB.json";

  $("#usersTable").DataTable({
    responsive: true,
    paging: true,
    searching: true,
    ordering: true,
    lengthMenu: [[10, 25, 50, -1], [10, 25, 50, I18n.t("datatable.all")]],
    language: { url: dataTableLangUrl }
  });
});
