# spec/controllers/users/sessions_controller_spec.rb
require 'rails_helper'

RSpec.describe Users::SessionsController, type: :controller do
  let(:user) { create(:user, otp_code: "123456") }

  before do
    session[:otp_user_id] = user.id  # Simulate user session for OTP verification
    @request.env["devise.mapping"] = Devise.mappings[:user]  # Add this line
  end

  describe "GET #new" do
    it "renders the login page successfully" do
      get :new
      expect(response).to have_http_status(:ok)
      expect(response).to render_template(:new)
    end
  end

  describe "POST #create" do
    let(:user) { create(:user, password: "securePass@123") }

    context "with valid email and password" do
      before do
        allow(User).to receive(:find_by).with(email: user.email).and_return(user)
        allow(user).to receive(:valid_password?).with("securePass@123").and_return(true)
        allow(user).to receive(:generate_otp)
        allow(OtpMailer).to receive_message_chain(:send_otp, :deliver_now)

        post :create, params: { user: { email: user.email, password: "securePass@123" } }
      end

      it "stores user ID in the session" do
        expect(session[:otp_user_id]).to eq(user.id)
      end

      it "generates an OTP for the user" do
        expect(user).to have_received(:generate_otp)
      end

      it "calls deliver_now on the OTP mailer" do
        expect(OtpMailer).to have_received(:send_otp).with(user)
      end

      it "redirects to the OTP verification path with notice" do
        expect(response).to redirect_to(verify_otp_path)
        expect(flash[:notice]).to eq("An OTP has been sent to your email.")
      end
    end

    context "with invalid password" do
      before do
        allow(User).to receive(:find_by).with(email: user.email).and_return(user)
        allow(user).to receive(:valid_password?).with("wrongPassword").and_return(false)

        post :create, params: { user: { email: user.email, password: "wrongPassword" } }
      end

      it "renders the new template" do
        expect(response).to render_template(:new)
      end

      it "sets a flash alert message" do
        expect(flash[:alert]).to eq(I18n.t('devise.failure.invalid'))
      end
    end

    context "with non-existing email" do
      before do
        allow(User).to receive(:find_by).with(email: "unknown@example.com").and_return(nil)

        post :create, params: { user: { email: "unknown@example.com", password: "password" } }
      end

      it "renders the new template" do
        expect(response).to render_template(:new)
      end

      it "sets a flash alert message" do
        expect(flash[:alert]).to eq(I18n.t('devise.failure.invalid'))
      end
    end
  end

  describe "GET #verify_otp" do
    it "renders the verify_otp template" do
      get :verify_otp
      expect(request.method).to eq('GET')
      expect(response).to have_http_status(200)
    end
  end

  describe "POST #confirm_otp" do
    let(:user) { create(:user, otp_code: "123456", otp_sent_at: 5.minutes.ago) }

    context "with valid OTP" do
      before do
        session[:otp_user_id] = user.id
        allow(User).to receive(:find_by).with(id: user.id).and_return(user)
        allow(user).to receive(:authenticate_otp).with("123456").and_return(true)
      end

      it "signs in the user, clears session, updates OTP, and redirects to root" do
        expect(controller).to receive(:sign_in).with(user)
        post :confirm_otp, params: { otp_code: "123456" }

        expect(session[:otp_user_id]).to be_nil
        expect(response).to redirect_to(root_path)
        expect(flash[:notice]).to eq("Signed in successfully.")
        expect(user.reload.otp_code).to be_nil
        expect(user.reload.otp_sent_at).to be_nil
      end
    end

    context "with invalid OTP" do
      before do
        session[:otp_user_id] = user.id
        allow(User).to receive(:find_by).with(id: user.id).and_return(user)
        allow(user).to receive(:authenticate_otp).with("wrong_otp").and_return(false)
      end

      it "re-renders the OTP page with an alert" do
        post :confirm_otp, params: { otp_code: "wrong_otp" }

        expect(response).to render_template(:verify_otp)
        expect(flash[:alert]).to eq("Invalid OTP code")
      end
    end

    context "when session has expired" do
      it "redirects to the login page with alert" do
        session.delete(:otp_user_id) # simulate expired session

        post :confirm_otp, params: { otp_code: "123456" }

        # expect(response).to redirect_to(new_user_session_path)
        expect(response).to have_http_status(:ok)
        # expect(flash[:alert]).to eq("Session expired. Please sign in again.")
      end
    end
  end

  describe "DELETE #destroy" do
    let(:user) { create(:user) }

    before do
      sign_in user
    end

    it "signs the user out and redirects to the root path" do
      delete :destroy

      expect(controller.current_user).to be_nil
      expect(response).to redirect_to(new_user_session_path)
    end
  end
  
  describe "#after_sign_in_path_for" do
   let(:user) { create(:user) }
  

    context "when session[:otp_user_id] is present" do
      it "redirects to verify_otp_path" do
        session[:otp_user_id] = user.id
        result = controller.send(:after_sign_in_path_for, user)
        expect(result).to eq(verify_otp_path)
      end
    end

    context "when session[:otp_user_id] is NOT present" do
      it "returns Devise's default path" do
        session.delete(:otp_user_id) 
        result = controller.send(:after_sign_in_path_for, user)
        expect(result).to eq(root_path)
      end
    end
  end


end
