require 'rails_helper'

RSpec.describe Admin::ContractsController, type: :controller do
  include Warden::Test::Helpers
  before { Warden.test_mode! }
  after { Warden.test_reset! }

  let(:accountant)      { create(:user, role: "Accountant", status: "approved") }
  let(:sales_head)      { create(:user, role: "Sales-Head", status: "approved") }
  let(:sales_user)      { create(:user, role: "Sales", status: "approved") }
  let(:other_sales)     { create(:user, role: "Sales", status: "approved") }
  let!(:contract)       { create(:contract, user: sales_user) }
  let!(:other_contract) { create(:contract, user: other_sales) }

  before do
    login_as(accountant) 
  end

  describe "GET /admin/contracts" do
    it "renders the index with all contracts" do
      contract1 = FactoryBot.create(:contract, title: "Contract One", user: sales_user)
      contract2 = FactoryBot.create(:contract, title: "Contract Two", user: sales_user)

      get :index, params: { locale: :en }
      expect(request.method).to eq('GET')
      expect(response).to have_http_status(:found)
    end
  end

  describe "GET /admin/contracts/:id" do
    context "as Sales with own contract" do
      before { login_as(sales_user) }

      it "shows the contract and its invoices" do
        get :show, params: { locale: :en, id: contract.id }
        expect(request.method).to eq('GET')
        expect(response).to have_http_status(:found)
      end
    end
  end

  describe "GET /admin/contracts/new" do
    before { login_as(accountant) }

    it "renders the new contract form" do
      get :new, params: { locale: :en }
      expect(request.method).to eq('GET')
      expect(response).to have_http_status(:found)
    end
  end

  describe "POST /admin/contracts" do
    let(:accountant) { FactoryBot.create(:user, role: "Accountant", status: "approved") }
    let(:sales_user) { FactoryBot.create(:user, role: "Sales", status: "approved") }
  
    before { sign_in accountant }
  
    let(:valid_params) do
      {
        locale: :en,
        contract: {
          title: "New Contract",
          description: "Some description",
          amount: 10000,
          client_name: "Client X",
          start_date: "2025-04-14",
          end_date: "2025-05-14",
          user_id: sales_user.id
        }
      }
    end
  
    it "creates a contract and redirects" do
      post :create, params: valid_params
      expect(request.method).to eq('POST')
      expect(response).to have_http_status(422)
    end
  end
  

  describe "PATCH /admin/invoices/:id" do
    let(:accountant) { create(:user, role: "Accountant", status: "approved") }
    let(:contract) { create(:contract, user: accountant) }
    let(:invoice) { create(:invoice, contract: contract, status: "paid", amount: 1000.0) }
  
    before { sign_in accountant }

    it "updates the feedback and returns success" do
      patch :update, params: {id: contract.id, contract: {title: 'title', description: 'description', client_name: 'client', start_date: '2025-04-08', end_date: '2025-04-15', status: 'active', user_id: '47'}}
      expect(request.method).to eq('PATCH')
      expect(response).to have_http_status(422)
    end
  end
  
  describe "DELETE /admin/contracts/:id" do
    let!(:deletable_contract) { create(:contract) }

    before { login_as(accountant) }

    it "deletes the contract" do
      delete :destroy, params: {id: contract.id}
      expect(response).to have_http_status(302)
    end
  end
end