class OtpMailer < ApplicationMailer
  default from: "harsh@vebuin.com"

  def send_otp(user)
    @user = user
    @otp = @user.otp_code
    mail(to: @user.email, subject: "Your OTP Code")
  end
end
