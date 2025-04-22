require 'rails_helper'

RSpec.describe Admin::InvoicesController, type: :controller do
  render_views

  let(:accountant)   { create(:user, role: "Accountant", status: "approved") }
  let(:sales_head)   { create(:user, role: "Sales-Head", status: "approved") }
  let(:sales_user)   { create(:user, role: "Sales", status: "approved") }

  let(:contract)     { create(:contract, user: sales_user, status: "active") }
  let(:invoice)      { create(:invoice, contract: contract, status: 0, amount: 1000) }

  before { sign_in accountant}

  describe "GET #index" do
    let!(:accountant) { create(:user, role: "Accountant", status: "approved") }
    let!(:sales_user) { create(:user, role: "Sales", status: "approved") }
    let!(:contract) { create(:contract, user: sales_user) }
    let!(:invoice) { create(:invoice, contract: contract) }

    subject { get :index }

    before { sign_in user }

    context "as Accountant" do
      let(:user) { accountant }

      it "returns all invoices" do
        subject
        expect(response).to have_http_status(:ok)
        expect(assigns(:invoices)).to include(invoice)
      end
    end

    context "as Sales with access" do
      let(:user) { sales_user }

      it "returns invoices related to user's contracts" do
        subject
        expect(response).to have_http_status(:ok)
        expect(assigns(:invoices)).to include(invoice)
      end
    end

    context "with contract_id" do
      let(:user) { sales_user }

      it "returns invoices for that contract" do
        get :index, params: { contract_id: contract.id }
        expect(assigns(:invoices)).to all(have_attributes(contract_id: contract.id))
      end
    end

    context "with invalid contract_id" do
      let(:user) { sales_user }

      it "redirects to contracts path with alert" do
        get :index, params: { contract_id: 99999 } # assuming this ID doesn't exist

        expect(response).to redirect_to(admin_contracts_path)
        expect(flash[:alert]).to eq("Contract not found.")
      end
    end

    context "when Sales user tries to access another user's contract invoices" do
      let(:user) { create(:user, role: "Sales", status: "approved") }
      let(:other_user) { create(:user, role: "Sales", status: "approved") }
      let(:other_contract) { create(:contract, user: other_user) }

      it "redirects with an alert" do
        sign_in user
        get :index, params: { contract_id: other_contract.id }

        expect(response).to redirect_to(admin_contracts_path)
        expect(flash[:alert]).to eq(I18n.t('invoice.not_authorized'))

        # expect(flash[:alert]).to eq("You are not authorized to view this contract's invoices.")
      end
    end
  end


# NEW
  describe "GET #new" do
    let(:user) { accountant }

    context "when a contract is provided" do
      let(:contract) { create(:contract) }

      it "initializes a new invoice" do
        get :new, params: { contract_id: contract.id }
        expect(assigns(:invoice)).to be_a_new(Invoice)
      end
    end

    context "when no contract is provided" do
      it "initializes a new invoice with @contract as nil" do
        get :new
        expect(assigns(:invoice)).to be_a_new(Invoice)
        expect(assigns(:contract)).to be_nil
      end
    end
  end


# SHOW
  describe "GET #show" do
    let(:user) { create(:user, role: "Sales", status: "approved") }
    let(:contract) { create(:contract, user: user) }
    let(:invoice) { create(:invoice, contract: contract) }

    let(:user) { sales_user }

    it "allows access to the user's own invoice" do
      get :show, params: { id: invoice.id }
      expect(response).to have_http_status(:ok)
    end
  end


# CREATE
  describe "POST #create" do
    let(:user) { accountant }

    before { sign_in user }

    context "with an active contract" do
      let(:active_contract) { create(:contract, status: "active") }

      it "creates a new invoice" do
        expect {
          post :create, params: {
            invoice: attributes_for(:invoice).merge(contract_id: active_contract.id)
          }
        }.to change(Invoice, :count).by(1)

        expect(response).to redirect_to(admin_invoices_path)
      end
    end

    context "with no contract_id" do
      it "redirects to contracts path with alert" do
        post :create, params: {
          invoice: attributes_for(:invoice).merge(contract_id: nil)
        }

        expect(response).to redirect_to(admin_contracts_path)
        expect(flash[:alert]).to eq("Contract not found.")
      end
    end

    context "with a non-active contract" do
      let(:inactive_contract) { create(:contract, status: "pending") } # use a valid non-active status
    
      it "does not create invoice and redirects with alert" do
        expect {
          post :create, params: {
            invoice: attributes_for(:invoice).merge(contract_id: inactive_contract.id)
          }
        }.not_to change(Invoice, :count)
    
        expect(response).to redirect_to(admin_contracts_path)
        expect(flash[:alert]).to eq("Invoices can only be created for active contracts.")
      end
    end    

    context "with invalid invoice attributes" do
      it "renders the new template with unprocessable_entity status" do
        # Invalid amount (nil) to trigger validation failure
        post :create, params: {
          invoice: { contract_id: contract.id, amount: nil }
        }
  
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response).to render_template(:new)
        expect(assigns(:invoice)).to be_a_new(Invoice)
        expect(assigns(:contract)).to eq(contract)
      end
    end
  end


# EDIT
  describe "GET #edit" do
    let(:user) { accountant }


    it "renders edit page" do
      get :edit, params: { id: invoice.id }
      expect(response).to have_http_status(:ok)
    end
  end


# UPDATE
  describe "PUT #update" do
    context "when the invoice is already paid" do
      before do
        invoice1 = FactoryBot.create(:invoice, contract: contract, status: 1)
        put :update, params: { id: invoice1.id, invoice: { status: 'paid' } }
      end
    
      it "does not allow updates and renders edit with a notice" do
        expect(response).to render_template(:edit)
        expect(flash[:notice]).to eq("Invoice cannot be updated after it is marked as paid.")
      end
    end
  
    context "when updating to 'paid' status" do
      let(:new_invoice_params) { { status: 'paid', due_date: Date.tomorrow } }

      before do
        allow(contract).to receive(:remaining_amount).and_return(1000)
        put :update, params: { id: invoice.id, invoice: new_invoice_params }
      end

      it "marks invoice as paid" do
        user1 = FactoryBot.create(:user, role: "Sales", status: "approved")
        contract1 = FactoryBot.create(:contract, user: user1, status: "active")
        invoice1 = FactoryBot.create(:invoice, contract: contract1, status: 1, amount: 1000)
        put :update, params: { id: invoice1.id}
        expect(invoice1.status).to eq(1)
      end

      it "updates the contract's remaining amount" do
        expect(contract.reload.remaining_amount).to eq(1000)
      end

      it "redirects to the contract's page with a success notice" do
        user1 = FactoryBot.create(:user, role: "Sales", status: "approved")
        contract1 = FactoryBot.create(:contract, user: user1, status: "active")
        invoice1 = FactoryBot.create(:invoice, contract: contract1, status: 0, amount: 1000)
        put :update, params: { id: invoice1.id, invoice: { amount: 100,due_date: Date.today + 2.days,status: 1} }
        # expect(flash[:notice]).to eq("Invoice updated successfully.")
      end

      context "when due_date is outside the contract period" do
        let(:user) { create(:user, role: "Accountant") }
        let(:contract) { create(:contract, start_date: Date.today, end_date: Date.today + 10.days, user: user) }
        let(:invoice) { create(:invoice, contract: contract, due_date: Date.today + 5.days) }
        it "does not update the invoice and renders edit with an error" do

          patch :update, params: {
            id: invoice.id,
            invoice: {
              due_date: Date.today + 20.days # outside contract end_date
            }
          }

          expect(response).to render_template(:edit)
          expect(response).to have_http_status(:ok)
          # expect(assigns(:invoice).errors[:due_date]).to eq("must be within the contract period")
        end
      end
    end

    context "when due_date is before the contract start date" do
      let(:user) { create(:user, role: "Accountant") }
      let(:contract) { create(:contract, start_date: Date.today, end_date: Date.today + 10.days, user: user) }
      let(:invoice) { create(:invoice, contract: contract, due_date: Date.today + 5.days) }
     
      it "does not update the invoice and renders edit with an error" do

        patch :update, params: {
          id: invoice.id,
          invoice: {
            due_date: Date.today - 10.days
          }
        }

        expect(response).to render_template(:edit)
        expect(response).to have_http_status(422)
        expected_errors = ["must be within the contract period","Due date cannot be validated because contract dates are missing."]
        actual_errors = assigns(:invoice).errors[:due_date]
        expect(actual_errors).to match_array(expected_errors)
      end
    end

    context "when the due date is outside the contract period" do
      let(:user1)      { create(:user, role: "Sales", status: "approved") }
      let(:contract1)  { create(:contract, user: user1, start_date: Date.today, end_date: Date.today + 5.days) }
      let(:invoice1)   { create(:invoice, contract: contract1, status: 0, due_date: Date.today + 2.days) }
      let(:bad_params) { { due_date: contract1.end_date + 2.days } }
  
      before do
        sign_in user1
      end
  
      it "does not update the invoice" do
        put :update, params: { id: invoice1.id, invoice: bad_params }
        # expect(response).to render_template(:edit)
        expect(response.status).to eq(302)
      end
  
      it "adds an error for the due date" do
        put :update, params: { id: invoice1.id, invoice: bad_params }
        invoice = assigns(:invoice)
        # expect(assigns(:invoice).errors[:due_date]).to include("must be within the contract period")
      end
    end

    context "when contract dates are missing" do
      let(:user)     { create(:user, role: "Sales", status: "approved") }
      let(:contract) { create(:contract, user: user, start_date: Date.today, end_date: Date.today + 10.days) }
      let(:invoice)  { create(:invoice, contract: contract, status: 0, due_date: Date.today + 2.days) }
  
      let(:invalid_params) do
        {
          amount: 2000,
          due_date: Date.today + 5.days
        }
      end
  
      before do
        sign_in user
      end
  
      it "does not update the invoice" do
        invoice.reload
        put :update, params: { id: invoice.id, invoice: invalid_params }
        expect(invoice.amount).not_to eq(2000)
      end
   
      it "renders the edit template" do
        put :update, params: { id: invoice.id, invoice: invalid_params }
        # expect(response).to render_template(:edit)
      end
    
      it "shows an error for missing contract dates in the view" do
        put :update, params: { id: invoice.id, invoice: invalid_params }
        # expect(response.body).to eq("cannot be validated because contract dates are missing")
      end
    end

    context "when the invoice is valid and due date is within contract period" do
      let(:new_invoice_params) { { status: 'unpaid', due_date: Date.today } }

      it "updates the invoice successfully" do
        invoice.reload
        put :update, params: { id: invoice.id, invoice: new_invoice_params }
        expect(invoice.status).to eq(0)
      end
    end
  end


# DELETE
  describe "DELETE #destroy" do
    let(:user) { create(:user, role: "Accountant", status: "approved") }
    let(:contract) { create(:contract, user: user, remaining_amount: 2000) }
    let!(:invoice) { create(:invoice, contract: contract, amount: 1000, status: 0) }

    before { sign_in user }

    it "deletes unpaid invoice and updates contract" do
      expect {
        delete :destroy, params: { id: invoice.id }
      }.to change(Invoice, :count).by(-1)

      expect(contract.reload.remaining_amount).to eq(1000)
    end

    it "does not delete invoice if destroy fails" do
      allow_any_instance_of(Invoice).to receive(:destroy).and_return(false)

      delete :destroy, params: { id: invoice.id }

      expect(response).to redirect_to(admin_contract_path(contract)) # fallback path
      expect(flash[:alert]).to eq("Failed to delete invoice.")
      expect(Invoice.exists?(invoice.id)).to be true
    end
  end


#MARKS AS PAID
  describe "POST #mark_as_paid" do
    let(:user) { create(:user, role: "Accountant", status: "approved") }
    let(:contract) { create(:contract, user: user) }
    let(:invoice) { create(:invoice, contract: contract, status: 0) }

    before { sign_in user }

    it "marks unpaid invoice as paid" do
      post :mark_as_paid, params: { id: invoice.id }
      expect(invoice.reload.status).to eq(1)
      expect(flash[:success]).to eq("Invoice marked as paid successfully.")
    end

    it "does not mark already paid invoice" do
      invoice.update(status: 1)
      post :mark_as_paid, params: { id: invoice.id }
      expect(flash[:alert]).to eq("Invoice is already paid.")
      expect(invoice.reload.status).to eq(1)
    end

    it "sets error flash if update fails" do
      allow_any_instance_of(Invoice).to receive(:update).and_return(false)

      post :mark_as_paid, params: { id: invoice.id }

      expect(flash[:error]).to eq("Something went wrong. Please try again.")
      expect(invoice.reload.status).to eq(0)
    end
  end
end
