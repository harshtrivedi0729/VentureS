class ApplicationController < ActionController::Base
  before_action :set_locale

  before_action :authenticate_user!, unless: -> { devise_controller? }

  rescue_from CanCan::AccessDenied do |exception|
    redirect_to root_path, alert: exception.message
  end

    # Redirect to login page after sign-up
    def after_sign_up_path_for(resource)
      new_user_session_path
    end

  def after_sign_out_path_for(resource_or_scope)
    new_user_session_path # Redirect to sign-in page after logout
  end

  def after_resetting_password_path_for(resource)
    new_session_path(resource_name) # Redirects to the login page
  end

  def authenticate_accountant!
    redirect_to root_path, alert: "Access denied." unless current_user.accountant?
  end


  private

  def set_locale
    I18n.locale = params[:locale] || session[:locale] || I18n.default_locale
    session[:locale] = I18n.locale
  end

  # Ensure locale is included in URL helpers only when necessary
  def default_url_options
    { locale: I18n.locale == I18n.default_locale ? nil : I18n.locale }
  end
end
