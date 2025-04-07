module Admin
  class Admin::QuestionAnswersController < Admin::BaseAdminController
    before_action :set_form
    before_action :set_question, only: [:new, :create]

    def new
      @question_answer = QuestionAnswer.new
      @form_submit = FormSubmit.find_by(id: params[:form_submit_id])

      unless @form_submit
        redirect_to admin_form_path(@form), alert: "Form submission not found."
      end
    end

    def create
      @question_answer = QuestionAnswer.new(question_answer_params)
      # Ensure `option_ids` is handled correctly
      @question_answer.option_ids = params.dig(:question_answer, :option_ids)&.reject(&:blank?) || []
      if @question_answer.save
        flash[:success] = "Answer saved successfully"
        redirect_to admin_form_path(@form)
      else
        flash[:error] = "Failed to save answer: #{@question_answer.errors.full_messages.join(", ")}"
        render :new, status: :unprocessable_entity
      end
    end

    private

    def set_form
      @form = Form.find_by(id: params[:form_id])
      redirect_to admin_forms_path, alert: "Form not found." unless @form
    end

    def set_question
      @question = @form.questions.find_by(id: params[:question_id])
      redirect_to admin_form_path(@form), alert: "Question not found." unless @question
    end

    def question_answer_params
      if params[:question_answer].present?
        params.require(:question_answer).permit(:form_submit_id, :question_id, :answer_text, :additional_remark, option_ids: [])
      else
        params.permit(:form_id, :question_id, :answer_text, :additional_remark, option_ids: []).transform_keys do |key|
          key == "form_id" ? "form_submit_id" : key
        end
      end
    end
  end
end