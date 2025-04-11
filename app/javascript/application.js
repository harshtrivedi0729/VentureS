// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
// import "bootstrap"
// import "./core/bootstrap.js"

//= require rails-ujs
//= require_tree .

//= require jquery3
//= require popper
//= require bootstrap-sprockets
//= require jquery
//= require datatables

//= require admin/users

document.addEventListener("DOMContentLoaded", function () {
  document.body.style.overflow = "hidden";
  document.documentElement.style.overflow = "hidden";
});

document.getElementById('upload').addEventListener('change', function(event) {
  let reader = new FileReader();
  reader.onload = function() {
    document.getElementById('profilePreview').src = reader.result;
  }
  reader.readAsDataURL(event.target.files[0]);
});


document.addEventListener("DOMContentLoaded", function() {
  var flashToast = document.getElementById("flashToast");
  if (flashToast) {
    var toast = new bootstrap.Toast(flashToast);
    toast.show();
  }
});


document.getElementById("upload").addEventListener("change", function(event) {
  var reader = new FileReader();
  reader.onload = function() {
    document.getElementById("profilePreview").src = reader.result;
  };
  reader.readAsDataURL(event.target.files[0]);
});

// Listen for the AJAX success event on the question type form.
$(document).on('ajax:success', '[data-type="html"]', function(event) {
  var data = event.detail[0];  // The HTML returned from load_options
  // Use the id of the form to find the matching container.
  // If your form has an id like "question_type_form_123", then your container should be "options_container_123".
  // You can extract the index from the form id, or set it explicitly.
  var formId = $(this).attr('id');
  var index = formId.replace('question_type_form_', '');
  $("#options_container_" + index).html(data);
});


$(document).on("change", ".question-type-select", function () {
  let questionTypeId = $(this).val();
  let url = $(this).data("url");
  let container = $(this).data("container");

  $.ajax({
    url: url,
    type: "GET",
    data: { question_type_id: questionTypeId, container_id: container },
    dataType: "script"
  });
});

document.addEventListener('DOMContentLoaded', () => {
  const uploadInput = document.getElementById('upload');

  if (uploadInput) {
    uploadInput.addEventListener('change', function () {
      const file = this.files[0];
      const allowedTypes = ['image/jpeg', 'image/jpg', 'image/png'];

      if (file && !allowedTypes.includes(file.type)) {
        alert('Only JPG, JPEG, and PNG files are allowed.');
        this.value = ''; // Reset input
      }
    });
  }
});


import $ from "jquery";
import "datatables.net-bs5";

document.addEventListener("turbo:load", () => {
  $("#example-table").DataTable();
});

import { Turbo } from "@hotwired/turbo-rails";
Turbo.start();

import "bootstrap.bundle.min";
import "../packs/datatables";
import "../packs/datatables";
import './datatables';
import 'datatables.net-bs5';
import 'datatables.net-bs5/css/dataTables.bootstrap5.min.css';

import "menu";
import "./jquery.js";
import "@popperjs/core";
import "controllers";
import "@hotwired/turbo-rails";
import Rails from "@rails/ujs";
Rails.start();
import $ from 'jquery';
import 'datatables.net-bs5';
import 'datatables.net-responsive-bs5';
import 'datatables.net-buttons-bs5';
import 'datatables.net-buttons/js/buttons.html5';
import 'datatables.net-buttons/js/buttons.print';
import 'datatables.net-buttons/js/buttons.colVis';
