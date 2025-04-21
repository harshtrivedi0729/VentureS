# class Admin::OtpController < Admin::BaseAdminController
#   before_action :find_user

#   def verify
#   end
  
#   def check
#     if @user.otp_code == params[:otp]
#       sign_in(@user)
#       session.delete(:otp_user_id)
#       redirect_to root_path, notice: "OTP verified successfully"
#     else
#       flash[:alert] = "Invalid or expired OTP"
#       render :verify
#     end
#   end

#   private

#   def find_user
#     @user = User.find_by(id: session[:otp_user_id])
#     redirect_to new_user_session_path, alert: "Session expired" unless @user
#   end
# end


# RSpec Changes

class OtpController < ApplicationController
  before_action :find_user

  def verify
  end
  
  def check
    if @user.otp_code == params[:otp]
      sign_in(@user)
      session.delete(:otp_user_id)
      redirect_to root_path, notice: "OTP verified successfully"
    else
      # flash[:alert] = "Invalid or expired OTP. Please try again."
      flash[:alert] = t('otp.invalid_or_expired')
      render :verify
    end
  end

  private

  def find_user
    @user = User.find_by(id: session[:otp_user_id])

    if @user.nil?
      redirect_to new_user_session_path, alert: "Session expired. Please log in again."
    end
  end
end
