class Admin::FormSubmitsController < Admin::BaseAdminController
  before_action :authenticate_user!

  def index
    @forms = Form.where(status: "approved")
  end

  def new
    @form = Form.find(params[:form_id])
    @form_submit = FormSubmit.new
  end

  def create
    @form_submit = FormSubmit.new(form_submit_params)
    @form_submit.sales_id = current_user.id

    if @form_submit.save
      params[:answers].each do |q_id, answer|
        QuestionAnswer.create(
          form_submit_id: @form_submit.id,
          question_id: q_id,
          answer_text: answer[:answer_text],
          option_ids: answer[:option_ids]
        )
      end
      # redirect_to form_submits_path, notice: "Form submitted successfully!"
      redirect_to form_submits_path, notice: t('form.submit_success')

    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def form_submit_params
    params.require(:form_submit).permit(:form_id, :contract_id)
  end
end
