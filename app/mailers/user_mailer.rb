class UserMailer < ApplicationMailer
  default from: "harshtrivedi07@gmail.com"
  def approval_email(user)
    @user = user
    mail(to: @user.email, subject: "Your account has been approved!")
  end

  def rejection_email(user)
    @user = user
    mail(to: @user.email, subject: "Your signup request has been rejected")
  end
end
