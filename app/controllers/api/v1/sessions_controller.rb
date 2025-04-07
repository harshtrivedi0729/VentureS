# frozen_string_literal: true

class Api::V1::SessionsController <  ActionController::Base
  skip_before_action :verify_authenticity_token
  respond_to :json

  def create
    puts "---------------------------------------------#{params[:user][:email]}"
    user = User.find_by(email: params[:user][:email])

    if user&.valid_password?(params[:user][:password])
      user.generate_otp
      user.save
      OtpMailer.send_otp(user).deliver_now

      session[:otp_user_id] = user.id
      render json: { message: "OTP sent to your email", otp_required: true }, status: :ok
    else
      render json: { error: "Invalid email or password" }, status: :unauthorized
    end
  end

  def confirm_otp
    user = User.find_by(id: session[:otp_user_id])

    if user&.authenticate_otp(params[:otp_code])
      sign_in(user)
      session.delete(:otp_user_id)
      user.update(otp_code: nil, otp_sent_at: nil)

      render json: {
        message: "Signed in successfully",
        user: {
          id: user.id,
          email: user.email,
          role: user.role
        }
      }, status: :ok
    else
      render json: { error: "Invalid OTP code" }, status: :unauthorized
    end
  end

  def destroy
    sign_out(current_user)
    render json: { message: "Logged out successfully" }, status: :ok
  end

  private

  def respond_with(resource, _opts = {})
    render json: { message: 'Logged in', user: resource }, status: :ok
  end

  def respond_to_on_destroy
    render json: { message: "Session ended" }, status: :ok
  end
end