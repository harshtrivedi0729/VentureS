class Admin::QuestionsController < ApplicationController

  def create
    @form = Form.find(params[:form_id])
    @question = @form.questions.build(question_params)

    if @question.save
      flash[:notice] = "Question added successfully!"
      redirect_to form_path(@form)
    else
      flash[:alert] = "Error saving question. Please check fields."
      render :new
  end
  

  # def create
  #   @form = Form.find(params[:form_id])
  #   @question = @form.questions.new(question_params)

  #   if @question.save
  #     render json: { success: true, question: @question }
  #   else
  #     render json: { success: false, errors: @question.errors.full_messages }
  #   end
  # end

  private

  # def question_params
  #   params.require(:question).permit(:question_text, :question_type_id, :is_required)
  # end

  # def question_params
  #   params.require(:form).permit(
  #     questions_attributes: [
  #       :question_text, 
  #       :question_type_id, 
  #       options_attributes: [:option_text]
  #     ]
  #   )
  # end

  def question_params
    params.require(:question).permit(
      :question_text, 
      :question_type_id, 
      options_attributes: [:option_text, :_destroy]
    )
  end
end


