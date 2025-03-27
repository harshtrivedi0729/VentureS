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
      :title, :form_type, :contract_id, :status,
      questions_attributes: [
        :id, :question_text, :question_type_id, :_destroy,
        options_attributes: [:id, :option_text, :_destroy]
      ]
    )
  end 
end