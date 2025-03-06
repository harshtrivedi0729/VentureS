class UserMailer < ApplicationMailer
   default from: "admin@example.com"
  # def approval_email
  #   @user = params[:user]
  #   mail(to: @user.email, subject: 'Your Account Has Been Approved')
  # end

  # def rejection_email
  #   @user = params[:user]
  #   @signup_url = new_user_registration_url
  #   mail(to: @user.email, subject: 'Your Account Request Was Rejected')
  # end


  def approval_email(user)
    @user = user
    mail(to: @user.email, subject: "Your account has been approved!")
  end

  def rejection_email(user)
    @user = user
    mail(to: @user.email, subject: "Your signup request has been rejected")
  end
end
