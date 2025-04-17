module ControllerMacros
  def login_user(user = nil)
    user ||= FactoryBot.create(:user)
    sign_in user
  end
end
