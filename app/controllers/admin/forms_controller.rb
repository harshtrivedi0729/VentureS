class Admin::FormsController < ApplicationController
  load_and_authorize_resource
  before_action :set_form, only: %i[show edit update destroy approve reject submit_form]

  def index
    @forms = if current_user.accountant?
               Form.all
             else
               Form.where(status: "approved")
             end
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
      # Create a record in form_approvals table
      FormApproval.create(form_id: @form.id, approved_by_id: current_user.id, status: 'approved')
  
      redirect_to admin_forms_path, notice: 'Form approved successfully.'
    else
      redirect_to admin_forms_path, alert: 'Failed to approve form.'
    end
  end
  
  def reject
    if @form.update(status: 'rejected')
      # Create a record in form_approvals table
      FormApproval.create(form_id: @form.id, approved_by_id: current_user.id, status: 'rejected')
  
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
  #   @form = Form.find(params[:id])
  #   @form_submit = FormSubmit.create!(form_id: @form.id, user_id: current_user.id, contract_id: @form.contract_id)

  #   # Loop through each question to process the answers
  #   params[:form][:questions_attributes].each do |question_param|
  #     question_id = question_param[:question_id]
  #     question = @form.questions.find_by(id: question_id)
  
  #     if question
  #       case question.question_type.name
  #       when "Text"
  #         answer_text = question_param[:answer_text]
  #         QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: question.id, answer_text: answer_text) if answer_text.present?
  #       when "Checkbox"
  #         option_ids = question_param[:option_ids] # This should be an array of selected option IDs
  #         QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: question.id, options_id: option_ids) if option_ids.present?
  #       when "Selection"
  #         option_id = question_param[:option_ids] 
  #         QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: question.id, option_id: option_id) if option_id.present?
  #       # when "Radio Button"
  #       #   option_id = question_param[:option_ids][question_param[:question_id]]
  #       #   QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: question.id, option_id: option_id) if option_id.present?
  #       # end
  #     when "Radio Button"
  #       option_id = question_param[:option_ids]&.[](question_param[:question_id])
  #       QuestionAnswer.create(form_submit_id: @form_submit.id, question_id: question.id, option_id: option_id) if option_id.present?
  #     end
      
  #     end
  #   end
  
  #   redirect_to admin_forms_path, notice: "Form submitted successfully."
  # end

  def submit_form
    @form = Form.find(params[:id])
    @form_submit = FormSubmit.create!(form_id: @form.id, user_id: current_user.id, contract_id: @form.contract_id)
  
    errors = [] # Store validation errors
  
    # Ensure `params[:form][:questions_attributes]` exists and is not empty
    if params[:form].present? && params[:form][:questions_attributes].present?
      params[:form][:questions_attributes].each do |question_param|
        question_id = question_param[:question_id]
        question = @form.questions.find_by(id: question_id)
  
        if question
          case question.question_type.name
          when "Text"
            answer_text = question_param[:answer_text]
            if answer_text.present?
              QuestionAnswer.create!(form_submit_id: @form_submit.id, question_id: question.id, answer_text: answer_text)
            else
              errors << "Question '#{question.question_text}' is mandatory to answer."
            end
  
          when "Checkbox"
            option_ids = question_param[:option_ids] # This should be an array of selected option IDs
            if option_ids.present?
              QuestionAnswer.create!(form_submit_id: @form_submit.id, question_id: question.id, options_id: option_ids)
            else
              errors << "Question '#{question.question_text}' is mandatory to answer."
            end
  
          when "Selection"
            option_id = question_param[:option_ids]
            if option_id.present?
              QuestionAnswer.create!(form_submit_id: @form_submit.id, question_id: question.id, option_id: option_id)
            else
              errors << "Question '#{question.question_text}' is mandatory to answer."
            end
  
          when "Radio Button"
            option_id = question_param[:option_ids]&.[](question_param[:question_id])
            if option_id.present?
              QuestionAnswer.create!(form_submit_id: @form_submit.id, question_id: question.id, option_id: option_id)
            else
              errors << "Question '#{question.question_text}' is mandatory to answer."
            end
          end
        end
      end
    else
      errors << "You must answer all questions before submitting."
    end
  
    if errors.any?
      flash[:error] = errors.join("<br>").html_safe
      redirect_to request.referer || admin_forms_path
    else
      redirect_to admin_forms_path, notice: "Form submitted successfully."
    end
  end
  
  private
  
  def form_submit_params
    params.require(:form).permit(questions_attributes: [:question_id, :answer_text, { option_ids: [] }])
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
end