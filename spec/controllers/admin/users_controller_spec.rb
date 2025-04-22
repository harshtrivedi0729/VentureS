require 'rails_helper'

RSpec.describe Admin::UsersController, type: :controller do
  let(:accountant) { create(:user, role: "Accountant", status: "approved") }
  let(:sales_user) { create(:user, role: "Sales", status: "pending") }
  let(:sales_head) { create(:user, role: "Sales-Head", status: "approved", permissions: []) }

  before do
    sign_in accountant
  end
  
  describe "GET #index" do
    it "renders the index view and assigns users" do
      get :index
      expect(request.method).to eq('GET')
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET #show" do
    it "shows the user details" do
      get :show, params: { id: sales_user.id }
      expect(request.method).to eq('GET')
      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH #update - approve user" do
    it "approves the user and sends email" do
      sales_user
      expect(UserMailer).to receive(:approval_email).with(sales_user).and_return(double(deliver_now: true))
      patch :update, params: { id: sales_user.id, status: "approved" }

      expect(request.method).to eq('PATCH')
      expect(response).to have_http_status(302)
    end
  end

  describe "PATCH #update - reject user" do
    it "rejects the user and sends rejection email" do
      sales_user
      expect(UserMailer).to receive(:rejection_email).with(sales_user).and_return(double(deliver_now: true))
      patch :update, params: { id: sales_user.id, status: "rejected" }

      expect(request.method).to eq('PATCH')
      expect(response).to have_http_status(302)
    end
  end

  describe "PATCH #update - invalid status" do
    it "does not update and shows alert" do
      patch :update, params: { id: sales_user.id, status: "unknown" }
      # expect(flash[:alert]).to eq("Invalid status!")
      expect(flash[:alert]).to eq(I18n.t('user.invalid_status'))
      expect(sales_user.reload.status).not_to eq("unknown")
    end
  end

  describe "PATCH #assign_permissions" do
    context "when the user is a Sales-Head" do
      it "updates permissions and redirects with a success notice" do
        patch :assign_permissions, params: { id: sales_head.id, permissions: ['view_contracts', 'edit_contracts'] }
        expect(response).to redirect_to(admin_users_path)
        # expect(flash[:notice]).to eq("Permissions updated successfully.")
        expect(flash[:notice]).to eq(I18n.t('user.permissions_updated'))

      end
    end

    context "when the user is not a Sales-Head" do
      it "does not update permissions and redirects with an alert" do
        patch :assign_permissions, params: { id: sales_user.id, permissions: ['view_contracts'] }
        expect(response).to redirect_to(admin_users_path)
        # expect(flash[:alert]).to eq("Only Sales-Head permissions can be updated.")
        expect(flash[:alert]).to eq(I18n.t('user.sales_head_only_permissions'))

        expect(sales_user.reload.permissions).to be_empty
      end
    end
  end

end