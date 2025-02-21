# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  # before_action :configure_sign_in_params, only: [:create]
  # include Devise::Controllers::Helpers

    # Ensure authentication does not apply to Devise controllers
    # before_action :authenticate_user!, except: [:new, :create, :destroy]

    # Skip authentication for new, create, and OTP verification actions
    skip_before_action :authenticate_user!, only: [:new, :create, :verify_otp]

    def new
      # self.resource = resource_class.new(sign_in_params)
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
      puts "#{user}   #{user.email}"
      # user = User.find_by(email: params[:session][:email].downcase)

      # if user && user.authenticate(params[:session][:password])
      #   log_in user
      #   redirect_to user
      # else
      #   flash.now[:alert] = 'Invalid email/password combination'
      #   render 'new'
      # end

      if user&.valid_password?(params[:user][:password])
        # Store user ID in session for OTP verification
        session[:otp_user_id] = user.id

        # Generate and send OTP
        user.generate_otp
        user.save
        OtpMailer.send_otp(user).deliver_now

        # Redirect to OTP verification page
        redirect_to verify_otp_path, notice: 'An OTP has been sent to your email.'
      else
        flash[:alert] = 'Invalid email or password'
        render :new
      end
      # user = User.find_by(email: params[:user][:email])
  
      # if user&.valid_password?(params[:user][:password])
      #   user.generate_otp # Generate a new OTP
      #   user.save
      #   OtpMailer.send_otp(user).deliver_now
      #   session[:otp_user_id] = user.id
      #   redirect_to verify_otp_path and return
      # else
      #   flash[:alert] = "Invalid email or password"
      #   redirect_to new_user_session_path
      # end
    end

    def verify_otp
      # Render OTP verification form
    end

    def confirm_otp
      user = User.find_by(id: session[:otp_user_id])
  
      if user&.authenticate_otp(params[:otp_code])
        # Sign in the user and clear OTP session
        sign_in(user)
        session.delete(:otp_user_id)
        # redirect_to dashboard_path, notice: 'Signed in successfully.'
        redirect_to root_path, notice: 'Signed in successfully.'
      else
        flash[:alert] = 'Invalid OTP code'
        render :verify_otp
      end
    end

      # Ensure user is redirected to OTP verification if not verified
    def after_sign_in_path_for(resource)
      if session[:otp_user_id].present?
        verify_otp_path
      else
        super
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
