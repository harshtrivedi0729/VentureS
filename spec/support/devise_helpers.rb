# spec/support/devise_helpers.rb
module DeviseSpecHelper
  def sign_in_user(user)
    @request.env["devise.mapping"] = Devise.mappings[:user]
    sign_in user
  end
end
