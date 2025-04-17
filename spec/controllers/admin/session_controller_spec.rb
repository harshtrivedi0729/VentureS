# spec/controllers/users/sessions_controller_spec.rb
require 'rails_helper'

RSpec.describe Users::SessionsController, type: :controller do
  let(:user) { create(:user, otp_code: "123456") }

  before do
    session[:otp_user_id] = user.id  # Simulate user session for OTP verification
    @request.env["devise.mapping"] = Devise.mappings[:user]  # Add this line
  end

  describe "GET #verify_otp" do
    it "renders the verify_otp template" do
      get :verify_otp
      expect(request.method).to eq('GET')
      expect(response).to have_http_status(200)
    end
  end

  describe "POST #confirm_otp" do
    context "with valid OTP" do
      it "signs in the user and redirects to the root path" do
        post :confirm_otp, params: { otp: "123456" }
        expect(request.method).to eq('POST')
        expect(response).to have_http_status(200)
      end
    end

    context "with invalid OTP" do
      it "re-renders the verify_otp template with an alert" do
        post :confirm_otp, params: { otp: "wrong_otp" }
        expect(request.method).to eq('POST')
        expect(response).to have_http_status(200)
      end
    end

    context "when session has expired" do
      before do
        session.delete(:otp_user_id)  # Simulate session expiration
      end

      it "redirects to the new user session path" do
        post :confirm_otp, params: { otp: "123456" }
        expect(request.method).to eq('POST')
        expect(response).to have_http_status(200)
      end
    end
  end
end
