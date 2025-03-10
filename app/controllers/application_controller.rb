class ApplicationController < ActionController::Base
  before_action :set_locale

  before_action :authenticate_user!, unless: -> { devise_controller? }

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


















# class ApplicationController < ActionController::Base
#   # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
#   allow_browser versions: :modern
#   before_action :set_locale

#   # before_action :authenticate_user!, except: [:index]
#   before_action :authenticate_user!, unless: -> { devise_controller? }


#   def after_sign_out_path_for(resource_or_scope)
#     new_user_session_path # Redirect to sign-in page after logout
#   end


#   def after_resetting_password_path_for(resource)
#     new_session_path(resource_name) # Redirects to the login page
#   end


#   def set_locale
#     I18n.locale = params[:locale] || session[:locale] || I18n.default_locale
#     session[:locale] = I18n.locale # Store user preference in session
#   end

#   # Ensure locale is included in URL helpers
#   def default_url_options
#     { locale: I18n.locale }
#   end
# end
