class Admin::FormsController < ApplicationController
  before_action :set_form, only: %i[show edit update destroy approve reject submit_form]

  def index
    @forms = Form.all
  end

  def new
    @form = Form.new
    @contracts = Contract.all  # Fetch all contracts
    @form.questions.build  # Initialize a question
    @form.questions.first.options.build  # Initialize an option for the first question
  end 

  def create
    @form = Form.new(form_params)
    @form.created_by_id = current_user.id
    @form.status = 'pending'
    if @form.save
      redirect_to admin_forms_path, notice: 'Form successfully created!'
    else
      render :new
    end
  end  

  def show
    @form_questions = @form.questions.includes(:question_options) # Optimized query
    @form = Form.includes(questions: :options).find(params[:id])
    
  end

  def edit
  end

  def update
    if params[:form].present? # Check if form params exist
      if @form.update(form_params)
        redirect_to admin_forms_path, notice: 'Form updated successfully.'
      else
        render :edit, status: :unprocessable_entity
      end
    else
      redirect_to admin_forms_path, alert: 'Invalid form data.'
    end
  end
  
  def approve
    if @form.update(status: 'approved')
      redirect_to admin_forms_path, notice: 'Form approved successfully.'
    else
      redirect_to admin_forms_path, alert: 'Failed to approve form.'
    end
  end

  def reject
    @form = Form.find(params[:id]) # Ensure @form is fetched
    if @form.update(status: 'rejected')
      redirect_to admin_forms_path, notice: 'Form rejected successfully.'
    else
      redirect_to admin_forms_path, alert: 'Failed to reject form.'
    end
  end

  def destroy
    @form.destroy
    redirect_to admin_forms_path, notice: 'Form deleted successfully.'
  end



  # def submit_form
  #   @form_submit = FormSubmit.create(form_id: params[:form][:id])
  
    # Convert option_ids into an array to prevent errors
    # if params[:form][:questions_attributes].present?
    #   params[:form][:questions_attributes].each do |_key, value|
    #     value[:option_ids] = Array(value[:option_ids]) if value[:option_ids].present?
    #   end
    # end

    # if params[:form][:questions_attributes].present?
    #   if params[:form][:questions_attributes].is_a?(Hash)
    #     params[:form][:questions_attributes].each do |_key, value|
    #       if value.is_a?(Hash) && value["option_ids"].present?
    #         value["option_ids"] = Array(value["option_ids"])
    #       end
    #     end
    #   elsif params[:form][:questions_attributes].is_a?(Array)
    #     params[:form][:questions_attributes].each do |question|
    #       if question.is_a?(Hash) && question["option_ids"].present?
    #         question["option_ids"] = Array(question["option_ids"])
    #       end
    #     end
    #   end
    # end
    
  
  #   if params[:form][:answer_text].present?
  #     QuestionAnswer.create(
  #       form_submit_id: @form_submit.id,
  #       question_id: params[:form][:question_id],
  #       answer_text: params[:form][:answer_text]
  #     )
  #   end
  
  #   if params[:form][:questions_attributes][:option_ids].present?
  #     question_type = @form.questions.first.question_type.name
  
  #     if question_type == "Checkbox"
  #       QuestionAnswer.create(
  #         form_submit_id: @form_submit.id,
  #         question_id: params[:form][:questions_attributes][:question_id],
  #         options_id: params[:form][:questions_attributes][:option_ids]
  #       )
  #     elsif ["Rating", "Radio Button", "Selection"].include?(question_type)
  #       QuestionAnswer.create(
  #         form_submit_id: @form_submit.id,
  #         question_id: params[:form][:questions_attributes][:question_id],
  #         option_id: params[:form][:questions_attributes][:option_ids]
  #       )
  #     end
  #   end
  # end
  
  
  
  # Working for all question type.,but gives bad request.
  # def submit_form
  #   @form = Form.find(params[:id])

  #   @form_submit = FormSubmit.create!( form_id: @form.id, user_id: current_user.id, contract_id: @form.contract_id )
        
  #   if params[:form][:questions_attributes][:option_ids].present?
  #     # if @form.questions.first.question_type.name == "Selection" || @form.questions.first.question_type.name == "Rating"  || @form.questions.first.question_type.name == "Radio Button"
  #     #   QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: params[:form][:questions_attributes][:question_id], option_id: params[:form][:questions_attributes][:option_ids])
  #     # end
  #     @form.questions.each do |question|
  #       debugger
  #       if question.question_type.name == "Text"
  #         QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: params[:form][:questions_attributes][:question_id], answer_text: params[:form][:answer_text])
  #       end
  #       if question.question_type.name == "Checkbox"
  #         QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: params[:form][:questions_attributes][:question_id], options_id: params[:form][:questions_attributes][:option_ids])
  #       end
  #       if question.question_type.name == "Radio Button"
  #         QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: params[:form][:questions_attributes][:question_id], option_id: params[:form][:questions_attributes][:option_ids])
  #       end
  #       if question.question_type.name == "Selection"
  #         QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: params[:form][:questions_attributes][:question_id], option_id: params[:form][:questions_attributes][:option_ids])
  #       end
  #     end
  #   end
  #    redirect_to admin_forms_path, notice: "Form submitted successfully."
  # end


  def submit_form
    @form = Form.find(params[:id])
    @form_submit = FormSubmit.create!(form_id: @form.id, user_id: current_user.id, contract_id: @form.contract_id)
  debugger
    # Loop through each question to process the answers
    params[:form][:questions_attributes].each do |question_param|
      question_id = question_param[:question_id]
      question = @form.questions.find_by(id: question_id)
  
      if question
        case question.question_type.name
        when "Text"
          # Handle Text-based answers
          answer_text = question_param[:answer_text]
          QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: question.id, answer_text: answer_text) if answer_text.present?
  
        when "Checkbox"
          # Handle Checkboxes
          option_ids = question_param[:option_ids] # This should be an array of selected option IDs
          QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: question.id, options_id: option_ids) if option_ids.present?
  
        when "Radio Button", "Selection"
          binding.pry
          # Handle Radio Buttons or Dropdown Selections
          option_id = question_param[:option_ids] # This should be a single option ID
          QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: question.id, option_id: option_id) if option_id.present?
        end
      end
    end
  
    redirect_to admin_forms_path, notice: "Form submitted successfully."
  end
    

      private
      
      def set_form
       
        @form = Form.find(params[:id])
      end
      
      def form_submit_params
    
        params.permit(:form, :contract, responses: {})
      end


      
  def form_params
    
    params.require(:form).permit(
      :title, :form_type, :contract_id, :status,
      questions_attributes: [
        :id, :question_text, :question_type_id, :_destroy,
        options_attributes: [:id, :option_text, :_destroy]
      ]
    )
  end 


  
      
  # def form_params
  #   params.require(:form).permit(
  #     :title, :form_type, :contract_id, :status,
  #     questions_attributes: [
  #       :id, :question_text, :question_type_id, :_destroy,
  #       { option_ids: [] }, # Ensure option_ids is an array
  #       options_attributes: [:id, :option_text, :_destroy]
  #     ]
  #   )
  # end
  
end



# 28/03/2025
# =============================================
# <div class="container mt-4">
#   <div class="card shadow-lg">
#     <div class="card-body">
#       <h2 class="card-title text-primary"><%= @form.title %></h2>
#       <p><strong>Form Type:</strong> <%= @form.form_type.capitalize %></p>
#       <p><strong>Contract ID:</strong> <%= @form.contract_id %></p>
#     </div>
#   </div>

#   <% question_types = { 1 => "Text", 2 => "Multiple Choice", 3 => "Rating", 4 => "Selection", 5 => "Checkbox", 6 => "Radio Button" } %>

#   <% if @form.questions.any? %>
#   <%= form_with model: @form, url: submit_form_admin_form_path,method: "post", local: true, class: "needs-validation" do |f| %>
#   <div class="mt-4">
#     <% @form.questions.each do |question| %>
#     <div class="card mb-3 border-0 shadow-sm">
#       <div class="card-body bg-light rounded">
#         <h5 class="card-title">
#           <%= question.question_text %>
#           <% if question.is_required %>
#           <span class="text-danger">(Required)</span>
#           <% end %>
#         </h5>
#         <p><strong>Question Type:</strong> <%= question_types[question.question_type_id.to_i] %></p>

#         <% case question.question_type_id.to_i
#               when 1 %>
#         <!-- Text Field -->
#         <input type="text" class="form-control bg-white border-secondary" placeholder="Your answer here">

#         <% when 2, 5 %>
#         <!-- Multiple Choice (Checkbox) & Checkbox -->
#         <% question.options.each do |option| %>
#         <div class="form-check">
#           <input type="checkbox" class="form-check-input">
#           <label class="form-check-label"><%= option.option_text %></label>
#         </div>
#         <% end %>

#         <% when 3 %>
#         <!-- Rating -->
#         <div class="d-flex align-items-center">
#           <span class="me-2">Rate:</span>
#           <select class="form-select w-auto bg-white border-secondary">
#             <option>1</option>
#             <option>2</option>
#             <option>3</option>
#             <option>4</option>
#             <option>5</option>
#           </select>
#         </div>

#         <% when 4 %>
#         <!-- Selection (Dropdown) -->
#         <select class="form-select bg-white border-secondary">
#           <option>Select an option</option>
#           <% question.options.each do |option| %>
#           <option><%= option.option_text %></option>
#           <% end %>
#         </select>

#         <% when 6 %>
#         <!-- Radio Button -->
#         <% question.options.each do |option| %>
#         <div class="form-check">
#           <input type="radio" id=<%="#{option.id}" %> name=<%= "#{option.question_id}" %> value=<%= "#{option.option_text}"  %> class="form-check-input">
#           <label class="form-check-label" for=<%="#{option.id}"%>><%= option.option_text %></label>
#         </div>
#         <% end %>
#         <% end %>

#       </div>
#     </div>
#     <% end %>
#     <div class="d-flex justify-content-end mt-3">
#       <%= f.submit "Save Form", class: "btn btn-success fs-5 px-4 py-2 me-3" %>
#       <%= link_to "Cancel", admin_forms_path, class: "btn btn-secondary fs-5 px-4 py-2" %>
#     </div>
#     <% end %>
#   </div>
#   <% else %>
#   <div class="alert alert-warning mt-3">No questions available for this form.</div>
#   <% end %>
# </div>

