# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  # before_action :configure_sign_in_params, only: [:create]

    # Ensure authentication does not apply to Devise controllers
    before_action :authenticate_user!, except: [:new, :create, :destroy]

    def new
      super
    end
  
    # def create
    #   super
    # end

    # def create
    #   super do |user|
    #     user.generate_otp
    #     user.save
    #     OtpMailer.send_otp(user).deliver_now
    #     session[:otp_user_id] = user.id
    #     redirect_to verify_otp_path and return
    #   end
    # end

    def create
      user = User.find_by(email: params[:user][:email])
  
      if user&.valid_password?(params[:user][:password])
        user.generate_otp # Generate a new OTP
        user.save
        OtpMailer.send_otp(user).deliver_now
        session[:otp_user_id] = user.id
        redirect_to verify_otp_path and return
      else
        flash[:alert] = "Invalid email or password"
        redirect_to new_user_session_path
      end
    end
  
    def destroy
      super
    end

  # GET /resource/sign_in
  # def new
  #   super
  # end

  # POST /resource/sign_in
  # def create
  #   super
  # end

  # DELETE /resource/sign_out
  # def destroy
  #   super
  # end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
  # end
end
