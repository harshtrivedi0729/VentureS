class Admin::FormsController < Admin::BaseAdminController
  include FormConcern

  load_and_authorize_resource

  # def index
  #   @forms = current_user.accountant? ? Form.all : Form.where(status: "approved")
  # end

  def index
    if current_user.accountant?
      @forms = Form.all
    elsif current_user.sales_head?
      @forms = Form.where(status: "approved", created_by_id: current_user.id)
    else 
      @forms = Form.joins(:contract).where(status: "approved", contracts: { user_id: current_user.id })
    end
  end
  

  def new
    @form = Form.new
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
    @form_questions = @form.questions.includes(:question_options)
    @form = Form.includes(questions: :options).find(params[:id])
  end

  def edit; end

  def update
    if params[:form].present?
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
      FormApproval.create(form_id: @form.id, approved_by_id: current_user.id, status: 'approved')
      redirect_to admin_forms_path, notice: 'Form approved successfully.'
    else
      redirect_to admin_forms_path, alert: 'Failed to approve form.'
    end
  end

  def reject
    if @form.update(status: 'rejected')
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

 
  def submit_form
    @form = Form.find(params[:id])

    service = FormService.new(@form, current_user, params)

    if service.submit
      redirect_to admin_forms_path, notice: "Form submitted successfully."
    else
      flash[:error] = service.errors.join("<br>").html_safe
      redirect_to request.referer || admin_forms_path
    end
  end


  private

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