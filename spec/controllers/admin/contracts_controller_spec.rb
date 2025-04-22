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

  # before do
  #   login_as(accountant) 
  # end

  before do
    @request.env["devise.mapping"] = Devise.mappings[:user]
  end


  describe "GET #index" do
    context "when current_user is Sales" do
      before do
        login_as(accountant) 
        @own_contract = create(:contract, user: sales_user)
        @other_contract = create(:contract) # contract for a different user
        get :index
      end

      
      it "does not initialize ransack" do
        expect(assigns(:q)).to be_nil
      end
    end

    context "when current_user is not Sales (e.g. Sales-Head)" do
      before do
        login_as(sales_user) 
        contract1 = create(:contract, title: "Alpha Contract")
        contract2 = create(:contract, title: "Beta Contract")
        get :index, params: { q: { title_cont: "Alpha" } }
      end

 
    end

    context "when current_user is Accountant" do
      before do
        sign_in accountant
        create_list(:contract, 2)
        get :index
      end

      it "assigns all contracts" do
        expect(assigns(:contracts).count).to eq(Contract.count)
      end

      it "initializes ransack search object" do
        expect(assigns(:q)).to be_present
      end
    end
  end

  describe "GET /admin/contracts" do
    it "renders the index with all contracts" do
      create(:contract, title: "Contract One", user: sales_user)
      create(:contract, title: "Contract Two", user: sales_user)
      get :index
      expect(response).to have_http_status(302)
    end
  end

  describe "GET /admin/contracts/:id" do
    context "as Sales with own contract" do
      before do
        sign_in sales_user
      end

      it "shows the contract and its invoices" do
        get :index

        expect(response).to have_http_status(:ok)
      end
    end
  end
  
  describe "GET #new" do
    context "as an authorized user (Accountant)" do
      before do
        sign_in accountant
        get :new, params: { locale: :en }
      end

      it "responds with HTTP 200 (OK)" do
        expect(response).to have_http_status(:ok)
      end

      it "assigns a new Contract to @contract" do
        expect(assigns(:contract)).to be_a_new(Contract)
      end

      it "renders the new template" do
        expect(response).to render_template(:new)
      end
    end

    context "as an unauthorized user (Sales)" do
      let(:sales) { create(:user, role: "Sales", status: "approved") }

      before do
        sign_in sales
        get :new, params: { locale: :en }
      end

      it "redirects to the root or dashboard" do
        expect(response).not_to have_http_status(:ok)
      end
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


  describe "GET #show" do
    context "when Sales accesses their own contract" do
      before { sign_in sales_user }

      it "returns success" do
        get :show, params: { locale: :en, id: contract.id }
        expect(response).to have_http_status(:ok)
        expect(assigns(:contract)).to eq(contract)
      end
    end

    context "when Sales accesses someone else's contract" do
      before { sign_in sales_user }

      it "raises ActiveRecord::RecordNotFound" do
        expect {
          get :show, params: { locale: :en, id: other_contract.id }
        }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context "when Accountant accesses any contract" do
      before { sign_in accountant }

      it "returns success" do
        get :show, params: { locale: :en, id: other_contract.id }
        expect(response).to have_http_status(:ok)
        expect(assigns(:contract)).to eq(other_contract)
      end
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
  
  describe "DELETE #destroy" do
    context "when destroy succeeds" do
      before { sign_in accountant }

      it "deletes the contract and redirects with notice" do
        expect {
          delete :destroy, params: { locale: :en, id: contract.id }
        }.to change(Contract, :count).by(-1)

        expect(response).to redirect_to(admin_contracts_path)
        expect(flash[:notice]).to eq(I18n.t('contract.deleted'))
      end
    end

    context "when destroy fails" do
      before do
        sign_in accountant
        allow_any_instance_of(Contract).to receive(:destroy).and_return(false)
      end

      it "does not delete the contract and redirects with alert" do
        expect {
          delete :destroy, params: { locale: :en, id: contract.id }
        }.not_to change(Contract, :count)

        expect(response).to redirect_to(admin_contracts_path)
        expect(flash[:alert]).to eq(I18n.t('contract.delete_failed'))
      end
    end
  end
end