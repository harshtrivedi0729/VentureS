class OtpController < ApplicationController
  before_action :find_user

  def verify
  end

  def check
    if @user.otp_code == params[:otp] && @user.otp_valid?
      sign_in(@user) # Devise sign-in after OTP verification
      session.delete(:otp_user_id)
      redirect_to root_path, notice: 'OTP verified successfully'
    else
      flash[:alert] = 'Invalid or expired OTP'
      render :verify
    end
  end

  private

  def find_user
    @user = User.find_by(id: session[:otp_user_id])
    redirect_to new_user_session_path, alert: 'Session expired' unless @user
  end
  # def check
  #   if @user.otp_code == params[:otp] && @user.otp_valid?
  #     session[:user_id] = @user.id
  #     redirect_to root_path, notice: 'OTP verified successfully'
  #   else
  #     flash[:alert] = 'Invalid or expired OTP'
  #     render :verify
  #   end
  # end

  # private

  # def find_user
  #   @user = User.find_by(id: session[:otp_user_id])
  #   redirect_to new_user_session_path, alert: 'Session expired' unless @user
  # end



end
