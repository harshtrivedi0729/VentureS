require 'rails_helper'

RSpec.describe Admin::FormsController, type: :controller do
  render_views 
  let(:accountant) { create(:user, role: "Accountant", status: "approved") }
  let(:sales_head) { create(:user, role: "Sales-Head", status: "approved") }
  let(:sales_user) { create(:user, role: "Sales", status: "approved") }
  let(:contract) { create(:contract, user: sales_user) }
  let!(:question_type) { create(:question_type) }
  let!(:form)      { create(:form, created_by: sales_head, contract: contract) }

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

  describe "GET #new" do
    context "as Sales-Head" do
      before { sign_in sales_head }

      it "assigns a new Form to @form and renders the new template" do
        get :new, params: { locale: :en }

        expect(assigns(:form)).to be_a_new(Form)
        expect(response).to have_http_status(:ok)
        expect(response).to render_template(:new)
      end
    end

    context "as Accountant" do
      before { sign_in accountant }

      it "assigns a new Form to @form and renders the new template" do
        get :new, params: { locale: :en }

        expect(assigns(:form)).to be_a_new(Form)
        expect(response).to have_http_status(:ok)
        expect(response).to render_template(:new)
      end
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

  let(:invalid_attributes) do
    valid_attributes.merge(title: "")  
  end

  describe "POST #create" do
    context "when save succeeds" do
      it "redirects to index with notice" do
        sign_in sales_head

        expect {
          post :create, params: { form: valid_attributes }
        }.to change(Form, :count).by(1)

        expect(response).to redirect_to(admin_forms_path)
        expect(flash[:notice]).to eq(I18n.t('form.created'))
      end
    end

    context "when save fails" do
      before do
        sign_in sales_head

        # Stub out save so that it returns false and hits the else branch
        allow_any_instance_of(Form).to receive(:save).and_return(false)

        # Prevent RSpec from looking for a real `new` template
        allow(controller).to receive(:render)
          .with(:new) { controller.head :ok }
      end

      it "renders the new template again" do
        post :create, params: { form: invalid_attributes }

        # We stubbed .head :ok in place of render, so we get 200 OK
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "PATCH #update" do
    context "when form parameters are valid" do
      it "updates the form and redirects with a success notice" do
        sign_in accountant

        patch :update, params: {
          id:   form.id,
          form: { title: "Updated Title" }
        }

        expect(response).to redirect_to(admin_forms_path)
        expect(flash[:notice]).to eq(I18n.t('form.updated'))
        expect(form.reload.title).to eq("Updated Title")
      end
    end

    context "when update fails" do
      before do
        sign_in accountant
  
        # Stub out the render call so it doesn't look for a template
        allow(controller).to receive(:render)
          .with(:edit, status: :unprocessable_entity) do
            controller.head :unprocessable_entity
          end
      end
  
      it "responds with 422 Unprocessable Entity" do
        patch :update, params: { id: form.id, form: { title: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context "when form parameters are missing" do
      it "redirects to index with an alert" do
        sign_in accountant

        patch :update, params: { id: form.id }

        expect(response).to redirect_to(admin_forms_path)
        expect(flash[:alert]).to eq(I18n.t('form.invalid_data'))
      end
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

  describe "#form_submit_params" do
    it "permits only :form, :contract, and a hash of responses" do
      raw = {
        "form"     => "fvalue",
        "contract" => "cvalue",
        "responses" => { "q1" => "a1", "q2" => "a2" },
        "evil"     => "bad",
        "nested"   => { "foo" => "bar" }
      }

      # Stub controller.params
      allow(controller).to receive(:params)
        .and_return(ActionController::Parameters.new(raw))

      # Call the private method
      permitted = controller.send(:form_submit_params)

      # Convert to a plain hash for easy comparison
      expect(permitted.to_h).to eq({
        "form"     => "fvalue",
        "contract" => "cvalue",
        "responses" => { "q1" => "a1", "q2" => "a2" }
      })
    end
  end

  describe "DELETE #destroy" do
    let!(:form) { create(:form, contract: contract, created_by: sales_head) }

    it "redirects with an alert if destroy fails" do
      sign_in accountant
      allow_any_instance_of(Form).to receive(:destroy).and_return(false)

      delete :destroy, params: { id: form.id, locale: :en }

      expect(response).to redirect_to(admin_forms_path)
      expect(flash[:alert]).to eq("Could not delete form.")
    end
  end

end
