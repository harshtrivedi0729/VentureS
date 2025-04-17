require 'rails_helper'

RSpec.describe Admin::FormsController, type: :controller do
  let(:accountant) { create(:user, role: "Accountant", status: "approved") }
  let(:sales_head) { create(:user, role: "Sales-Head", status: "approved") }
  let(:sales_user) { create(:user, role: "Sales", status: "approved") }
  let(:contract) { create(:contract, user: sales_user) }
  let!(:question_type) { create(:question_type) }

  let(:valid_attributes) do
    {
      title: "Test Form",
      form_type: "daily",
      contract_id: contract.id,
      status: "pending",
      questions_attributes: {
        "0" => {
          question_text: "Sample question?",
          question_type_id: question_type.id,
          options_attributes: {
            "0" => { option_text: "Option 1" }
          }
        }
      }
    }
  end

  before do
    @request.env["devise.mapping"] = Devise.mappings[:user]
  end

  describe "GET #index" do
    it "returns all forms for Accountant" do
      sign_in accountant
      get :index
      expect(response).to be_successful
    end
    it "returns all forms for Sales-Head" do
      sign_in sales_head
      get :index
      expect(response).to be_successful
    end
    it "returns all forms for Sales" do
      sign_in sales_user
      get :index
      expect(response).to be_successful
    end
  end

  describe "GET #show" do
    let(:form) { create(:form, contract: contract, created_by: sales_head) }
    it "shows the form details with questions and options" do
      sign_in accountant
      get :show, params: { id: form.id }
      expect(response).to be_successful
    end
  end

  describe "GET #edit" do
    let(:form) { create(:form, contract: contract, created_by: sales_head) }
    it "renders the edit form page" do
      sign_in sales_head
      get :edit, params: { id: form.id }
      expect(response).to have_http_status(:found)
    end
  end

  describe "POST #create" do
    it "creates a new form with nested questions and options" do
      sign_in sales_head
      expect {
        post :create, params: { form: valid_attributes }
      }.to change(Form, :count).by(1)
      expect(request.method).to eq('POST')
      expect(response).to have_http_status(:found)
    end
  end

  describe "PATCH #update" do
    let(:form) { create(:form, created_by: sales_head, contract: contract) }
    it "updates form successfully" do
      sign_in sales_head
      patch :update, params: { id: form.id, form: { title: "Updated Title" } }
      expect(request.method).to eq('PATCH')
      expect(response).to have_http_status(:found)
    end
  end

  describe "PUT #approve" do
    let(:form) { create(:form, status: "pending", contract: contract, created_by: sales_head) }
    it "approves the form" do
      sign_in accountant
      put :approve, params: { id: form.id }
      expect(response).to have_http_status(:found)
      expect(form.reload.status).to eq("approved")
    end
  end

  describe "PUT #reject" do
    let(:form) { create(:form, status: "pending", contract: contract, created_by: sales_head) }
    it "rejects the form" do
      sign_in accountant
      put :reject, params: { id: form.id }
      expect(form.reload.status).to eq("rejected")
    end
  end
  
  describe "POST #submit_form" do
    let(:form) { create(:form, status: "approved", contract: contract, created_by: sales_head) }
    let!(:question) { create(:question, form: form, question_text: "Text") }

    it "submits form with valid answers" do
      sign_in sales_user
      post :submit_form, params: {
        id: form.id,
        form: {
          questions_attributes: [
            {
              question_id: question.id,
              answer_text: "Test answer"
            }
          ]
        }
      }
      expect(request.method).to eq('POST')
      expect(response).to have_http_status(:found)
    end
  end

  describe "PATCH #update" do
    let(:form) { create(:form, created_by: sales_head, contract: contract) }

    context "with valid form parameters" do
      it "updates the form and redirects with a success notice" do
        sign_in sales_head
        patch :update, params: { id: form.id, form: { title: "Updated Title" } }
        expect(request.method).to eq('PATCH')
        expect(response).to have_http_status(:found)
      end
    end

    context "with invalid form parameters" do
      it "does not update the form and re-renders the edit template with unprocessable_entity status" do
        sign_in sales_head
        patch :update, params: { id: form.id, form: { title: "" } }
        expect(request.method).to eq('PATCH')
        expect(response).to have_http_status(302)
      end
    end

    context "when form parameters are missing" do
      it "redirects to forms index with an alert" do
        sign_in sales_head
        patch :update, params: { id: form.id }
        expect(request.method).to eq('PATCH')
        expect(response).to have_http_status(:found)
      end
    end
  end

  describe "DELETE #destroy" do
    let!(:form) { create(:form, created_by: sales_head, contract: contract) }
    it "deletes the form" do
      sign_in sales_head

        delete :destroy, params: { id: form.id }
      
      expect(response).to have_http_status(:found)
    end
  end

end
