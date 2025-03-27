class Admin::FormsController < ApplicationController
  before_action :set_form, only: %i[show edit update destroy approve reject]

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
    # @form = Form.new(form_params)
    # @contracts = Contract.all
    
    # # Filter out completely empty questions (but keep questions with options)
    # @form.questions.each do |question|
    #   if question.question_text.blank? || question.question_type_id.blank?
    #     debugger
    #     question.mark_for_destruction # Mark for removal without interfering with the association
    #   end
    # end
    
    # if @form.save
    #   redirect_to admin_forms_path, notice: 'Form created successfully.'
    # else
    #   render :new, status: :unprocessable_entity
    # end
    @form = Form.new(form_params)
    @form.created_by_id = current_user.id
    @form.status = 'pending'
    
    if @form.save
      redirect_to admin_forms_path, notice: 'Form successfully created!'
    else
      render :new
    end
  end
  

  # def create
  #   @form = Form.new(form_params)
  #   @contracts = Contract.all
  #   @form.created_by_id = current_user.id
  #   @form.status = 'pending'
   
  #   # Remove empty questions before saving
  #   @form.questions.each do |question|
  #     if question.question_text.blank? || question.question_type_id.blank?
  #       @form.questions.delete(question)
  #     end
  #   end
  #   binding.pry
  #   if @form.save
  #     redirect_to admin_forms_path, notice: 'Form created successfully.'
  #   else
  #     render :new, status: :unprocessable_entity
  #   end
  # end

  def show
    @form_questions = @form.questions.includes(:question_options) # Optimized query
    @form = Form.includes(questions: :options).find(params[:id])
    
  end

  def edit
  end

  def update
    if @form.update(form_params)
      redirect_to admin_forms_path, notice: 'Form updated successfully.'
    else
      render :edit
    end
  end

  def approve
    @form.update(status: 'approved')
    redirect_to admin_forms_path, notice: 'Form approved successfully.'
  end

  def reject
    @form.update(status: 'rejected')
    redirect_to admin_forms_path, alert: 'Form rejected.'
  end

  def destroy
    @form.destroy
    redirect_to admin_forms_path, notice: 'Form deleted successfully.'
  end

  def submit_form
    @form = Form.find(params[:id])
    @form_submit = FormSubmit.create!(form_id: @form.id, user_id: current_user.id)

    params[:answers].each do |question_id, answer_data|
      QuestionAnswer.create!(
        form_submit_id: @form_submit.id,
        question_id: question_id,
        answer_text: answer_data[:answer_text],
        additional_remark: answer_data[:additional_remark],
        option_ids: answer_data[:option_ids]
      )
    end

    redirect_to forms_path, notice: "Form submitted successfully."
  end

  private

  def set_form
    @form = Form.find(params[:id])
  end

  def form_params
    params.require(:form).permit(
      :title, :form_type, :contract_id,
      questions_attributes: [
        :id, :question_text, :question_type_id, :_destroy,
        options_attributes: [:id, :option_text, :_destroy]
      ]
    )
  end

  # def form_params
  #   params.require(:form).permit(
  #     :title, 
  #     :form_type, 
  #     :contract_id,  
  #     questions_attributes: [
  #       :id, 
  #       :question_text, 
  #       :question_type_id, 
  #       :_destroy, # Allow soft deletion
  #       options_attributes: [:id, :option_text, :_destroy]
  #     ]
  #   )
  # end
  
  
end















# ---------------------------------------------------------



# class Admin::FormsController < ApplicationController
#   before_action :set_form, only: %i[show edit update destroy approve reject]

#   def index
#     @forms = Form.all
#   end

#   def new
#     @form = Form.new
#     # befoe_action ma nakhvu
#     @contracts = Contract.all  # Fetch all contracts
#     @form.questions.build
#     @form.questions.build.question_options.build
#   end

#   def create
#     @form = Form.new(form_params)
#     @contracts = Contract.all
#     @form.created_by_id = current_user.id
#     @form.status = 'pending'
  
#     if @form.save
      
#       binding.pry
      
#       save_form_fields(@form, form_params[:questions_attributes])
#       redirect_to admin_forms_path, notice: 'Form created successfully.'
#     else
#       render :new
#     end
#   end
  
#   # def save_form_fields(form, questions_attributes)
#   #   return unless questions_attributes.present?
  
#   #   questions_attributes.each do |_, question_data|
#   #     field_text = question_data[:question_text]
#   #     field_type = question_data[:question_type_id].to_i # Ensure it's an integer
  
#   #     question = Question.new(
#   #       form_id: form.id,  # Use the correct form_id
#   #       question_type_id: field_type,
#   #       question_text: field_text,
#   #       is_remark: true
#   #     )
  
#   #     unless question.save
#   #       Rails.logger.error "Failed to save question: #{question.errors.full_messages}"
#   #     end
#   #   end
#   # end
  

#   # def create
#   #   @form = Form.new(form_params)
#   #   @contracts = Contract.all
#   #   @form.created_by_id = current_user.id
#   #   @form.status = 'pending'


#   #   if @form.save!
#   #     save_form_fields(form_params)
#   #     redirect_to admin_forms_path, notice: 'Form created successfully.'
#   #   else
#   #     render :new
#   #   end
#   # end


#   # # loop over
#   # def save_form_fields(form_params)
#   #   @field_text = form_params[:questions_attributes]["0"][:question_text]
#   #   @field_type = form_params[:questions_attributes]["0"][:question_type_id]
#   #   @field_form_id = 1
#   #   # @order = 0
#   #   # @is_required = true
#   #   @form_fields = Question.new({
#   #     :form_id => @field_form_id,
#   #     :question_type_id => @field_type,
#   #     :question_text => @field_text,
#   #     :is_remark => true
#   #   })
#   #   @form_fields.save!  
#   # end

#   def show
#     @form_questions = @form.questions
#     binding.pry
#   end

#   def edit
#   end

#   def update
#     if @form.update(form_params)
#       redirect_to admin_forms_path, notice: 'Form updated successfully.'
#     else
#       render :edit
#     end
#   end

#   def approve
#     @form.update(status: 'approved')
#     redirect_to admin_forms_path, notice: 'Form approved successfully.'
#   end

#   def reject
#     @form.update(status: 'rejected')
#     redirect_to admin_forms_path, alert: 'Form rejected.'
#   end

#   def destroy
#     @form.destroy
#     redirect_to admin_forms_path, notice: 'Form deleted successfully.'
#   end

#   def submit_form
#     @form = Form.find(params[:id])
#     @form_submit = FormSubmit.create!(form_id: @form.id, user_id: current_user.id)
  
#     params[:answers].each do |question_id, answer_data|
#       QuestionAnswer.create!(
#         form_submit_id: @form_submit.id,
#         question_id: question_id,
#         answer_text: answer_data[:answer_text],
#         additional_remark: answer_data[:additional_remark],
#         option_ids: answer_data[:option_ids]
#       )
#     end
  
#     redirect_to forms_path, notice: "Form submitted successfully."
#   end
  

#   private

#   def set_form
#     @form = Form.find(params[:id])
#   end


#   def save_form_fields(form, questions_params)
#     return unless questions_params.present?

#     questions_params.each do |_, question_data|
#       question = form.questions.create!(
#         question_text: question_data[:question_text],
#         question_type_id: question_data[:question_type_id]
#       )

#       # Save question options if available
#       if question_data[:options_attributes].present?
#         question_data[:options_attributes].each do |_, option_data|
#           question.options.create!(option_text: option_data[:option_text])
#         end
#       end
#     end
#   end

#   # def form_params
#   #   params.require(:form).permit(:title, :form_type, :contract_id,
#   #     questions_attributes: [:question_text, :question_type_id, 
#   #       options_attributes: [:option_text]])
#   # end

#   # def form_params
#   #   params.require(:form).permit(
#   #     :title, :form_type, :contract_id,
#   #     questions_attributes: [:id, :question_text, :question_type_id, :_destroy,
#   #     options_attributes: [:id, :option_text, :_destroy]]
#   #   )
#   # end

#   def form_params
#     params.require(:form).permit(
#       :title, :form_type, :contract_id,  
#       questions_attributes: [:id, :question_text, :question_type_id, :_destroy,
#                              options_attributes: [:id, :option_text, :question_id, :_destroy]]
#     )
#   end
  
# end





# ---------------------------------------------------------------------------------------------------------------------


# class Admin::FormsController < ApplicationController
#   before_action :authenticate_user!
#   before_action :set_form, only: [:show, :approve, :reject]
  
#   def index
#     if current_user.accountant?
#       @forms = Form.all  # Accountant should see all forms
#     elsif current_user.sales_head?
#       @forms = current_user.forms  # Sales-Head should see only their forms
#     else
#       @forms = Form.where(status: 'approved')  # Sales should see only approved forms
#     end
#   end
  
#   def new
#     @form = Form.new
#     @contracts = Contract.all
#   end

#   def create
#     @form = Form.new(form_params)
#     @form.created_by_id = current_user.id  # Assigning user ID correctly
#     @contracts = Contract.all
  
#     if @form.save
#       flash[:success] = "Form created successfully!"
#       redirect_to admin_forms_path
#     else
#       Rails.logger.info "Form Save Failed: #{@form.errors.full_messages}"
#       flash[:error] = "Failed to create form: #{@form.errors.full_messages.join(', ')}"
#       render :new
#     end
#   end
  
  
  

#   # def create
#   #   @form = Form.new(form_params)
#   #   @form.created_by_id = current_user.id
#   #   @form.status = "pending"

#   #   if @form.save
#   #     params[:questions].each do |q|
#   #       question = @form.questions.create(
#   #         question_text: q[:question_text],
#   #         question_type_id: q[:question_type_id],
#   #         is_required: q[:is_required] == "1"
#   #       )
#   #       q[:options]&.each do |opt|
#   #         question.question_options.create(option_text: opt[:option_text])
#   #       end
#   #     end
#   #     redirect_to admin_forms_path, notice: "Form created successfully!"
#   #   else
#   #     render :new, status: :unprocessable_entity
#   #   end
#   # end

  

#   def show; 
#   end

 

#   def approve
#     @form.update(status: "approved")
#     FormApproval.create!(form_id: @form.id, approved_by_id: current_user.id, status: "approved")
#     redirect_to forms_path, notice: "Form approved successfully!"
#   end

#   def reject
#     @form.update(status: "rejected")
#     FormApproval.create!(form_id: @form.id, approved_by_id: current_user.id, status: "rejected")
#     redirect_to forms_path, alert: "Form rejected."
#   end


#   private

#   def set_form
#     @form = Form.find(params[:id])
#   end

#   def form_params
#     params.require(:form).permit(
#       :title, :contract_id, :form_type,
#       questions_attributes: [:id, :text, :question_type, :_destroy,
#                              options_attributes: [:id, :text, :_destroy]]
#     )
#   end
# end






# class Admin::FormsController < ApplicationController
#   before_action :authenticate_user!
#   before_action :set_form, only: [ :show, :edit, :update, :destroy, :approve, :reject ]

#   def index
#     @forms = Form.all
#   end

#   def new
#     @form = Form.new
#   end

#   def create
#     @form = Form.new(form_params)
#     @form.created_by = current_user
#     @form.status = "pending" # Explicitly setting status

#     if @form.save
#       Rails.logger.info "✅ Form created successfully: #{@form.inspect}"
#       redirect_to admin_forms_path, notice: "Form successfully created."
#     else
#       Rails.logger.error "❌ Form creation failed: #{@form.errors.full_messages}"
#       flash[:alert] = @form.errors.full_messages.to_sentence
#       render :new, status: :unprocessable_entity
#     end
#   end

#   def edit
#   end  
  
#   def show
#     @form = Form.includes(questions: :question_options).find(params[:id])
#     @question_answers = {} # Hash to store answers if needed
    

#     if @form.nil?
#       redirect_to admin_forms_path, alert: "Form not found."
#     end
#   end

#   def update
#     if @form.update(form_params)
#       redirect_to @form, notice: "Form updated successfully."
#     else
#       render :edit
#     end
#   end

#   def destroy
#     @form.destroy
#     redirect_to forms_path, notice: "Form deleted."
#   end

#   def approve
#     if @form.update(status: "approved")
#       redirect_to admin_forms_path, notice: "Form approved successfully."
#     else
#       redirect_to admin_forms_path, alert: "Failed to approve the form."
#     end
#   end

#   def reject
#     if @form.update(status: "rejected")
#       redirect_to admin_forms_path, notice: "Form rejected successfully."
#     else
#       redirect_to admin_forms_path, alert: "Failed to reject form."
#     end
#   end

#   private

#   def set_form
#     @form = Form.find(params[:id])
#   end

#   # def form_params
#   #   params.require(:form).permit(:title, :form_type, :contract_id, questions_attributes: [ :id, :question_text, :question_type_id, :is_required, :_destroy, question_options_attributes: [ :id, :option_text, :_destroy ] ])   
#   # end

#   def form_params
#     params.require(:form).permit(
#       :title, 
#       :form_type, 
#       :contract_id, 
#       questions_attributes: [:question_text, :question_type, :is_required , options: [] , question_options_attributes: [:option_text]]
#     )
#   end 
# end



