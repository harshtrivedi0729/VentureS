class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # before_action :authenticate_user!, except: [:index]
  before_action :authenticate_user!, unless: -> { devise_controller? }


  def after_sign_out_path_for(resource_or_scope)
    new_user_session_path # Redirect to sign-in page after logout
  end


  def after_resetting_password_path_for(resource)
    new_session_path(resource_name) # Redirects to the login page
  end

end
