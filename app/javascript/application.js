// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
// import "bootstrap"
// import "./core/bootstrap.js"
import "bootstrap.bundle.min"
import "menu"
import "./jquery.js"
import "@popperjs/core"
import "controllers"
import "@hotwired/turbo-rails"
import Rails from "@rails/ujs"
Rails.start()

//= require jquery3
//= require popper
//= require bootstrap-sprockets