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
