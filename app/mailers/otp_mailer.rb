class OtpMailer < ApplicationMailer
  default from: 'no-reply@yourdomain.com'

  def send_otp(user)
    @user = user
    @otp = @user.otp_code # Ensure the User model has an otp_code field
    mail(to: @user.email, subject: 'Your OTP Code')
  end
end
