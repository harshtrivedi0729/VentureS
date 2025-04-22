# require 'rails_helper'

# RSpec.describe Admin::QuestionAnswersController, type: :controller do
#   let(:admin) { create(:user, :accountant) }
#   let(:form) { create(:form, created_by: admin, status: "approved") }
#   let(:question) { create(:question, form: form) }
#   let(:sales) { create(:user, :sales) }  
#   let(:form_submit) { create(:form_submit, form: form, user: sales) }

#   before do
#     sign_in admin
#   end

#   describe "GET #new" do
#     it "renders the new template with valid form_submit" do
#       get :new, params: { form_id: form.id, question_id: question.id, form_submit_id: form_submit.id }
#       expect(request.method).to eq('GET')
#       expect(response).to have_http_status(302)
#     end
#     it "redirects if form_submit is not found" do
#       get :new, params: { form_id: form.id, question_id: question.id, form_submit_id: -1 }
#       expect(flash[:alert]).to eq("Question not found.")
#     end
#   end

#   describe "POST #create" do
#     context "with valid parameters" do
#       it "creates a question_answer and redirects to form" do
#         post :create, params: {
#           form_id: form.id,
#           question_id: question.id,
#           question_answer: {
#             form_submit_id: form_submit.id,
#             question_id: question.id,
#             answer_text: "This is my answer",
#             option_ids: []
#           }
#         }
    
#         expect(response).to have_http_status(302)
#         expect(response).to redirect_to(admin_forms_path) 
#       end
#     end
  

#     context "with invalid parameters" do
#       it "does not create and renders :new" do
#         post :create, params: {
#           form_id: form.id,
#           question_id: question.id,
#           question_answer: {
#             form_submit_id: nil,   
#             question_id: question.id,
#             answer_text: "",    
#             option_ids: []        
#           }
#         }
#         expect(response).to have_http_status(302) 
#         expect(flash[:alert]).to be_present 
#       end
#     end 
#   end
# end
