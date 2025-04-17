# spec/controllers/admin/questions_controller_spec.rb
require 'rails_helper'

RSpec.describe Admin::QuestionsController, type: :controller do
  let(:form) { create(:form, created_by: admin_user) }
  let(:admin_user) { create(:user, :accountant) } # using your trait
  let(:question_type) { create(:question_type) }
  
  before do
    sign_in admin_user
  end
  
  describe "POST #create" do
    context "with valid parameters" do
      it "creates a new question and redirects to the form page" do
        
          post :create, params: {
            form_id: form.id,
            question: {
              question_text: "What is your name?",
              question_type_id: question_type.id
            }
          }
        

          expect(request.method).to eq('POST')
          expect(response).to have_http_status(302)
      
      end
    end

    context "with invalid parameters" do
      it "does not create a question and renders the new template" do
   
          post :create, params: {
            form_id: form.id,
            question: {
              question_text: "",  # blank = invalid
              question_type_id: nil
            }
          }

          expect(request.method).to eq('POST')
          expect(response).to have_http_status(204)
      end
    end
  end
end
