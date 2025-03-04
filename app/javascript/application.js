// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
// import "bootstrap"
// import "./core/bootstrap.js"

document.addEventListener("DOMContentLoaded", function() {
  document.body.style.overflow = "hidden";
  document.documentElement.style.overflow = "hidden";
});

import { Turbo } from "@hotwired/turbo-rails"
Turbo.start();

import "bootstrap.bundle.min"
import "menu"
import "./jquery.js"
import "@popperjs/core"
import "controllers"
import "@hotwired/turbo-rails"
import Rails from "@rails/ujs"
Rails.start()

//= require rails-ujs
//= require_tree .


//= require jquery3
//= require popper
//= require bootstrap-sprockets