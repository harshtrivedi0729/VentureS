class Admin::QuestionsController < Admin::BaseAdminController

  def create
    @form = Form.find(params[:form_id])
    @question = @form.questions.build(question_params)

    if @question.save
      # flash[:notice] = "Question added successfully!"
      flash[:notice] = t('questions.added_successfully')

      redirect_to admin_form_path(@form)
    else
      # flash[:alert] = "Error saving question. Please check fields."
      flash[:alert] = t('questions.save_error')

    end
  end

  private

  def question_params
    params.require(:question).permit(
      :question_text, 
      :question_type_id, 
      options_attributes: [:option_text, :_destroy]
    )
  end
end