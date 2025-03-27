module Admin
  class Admin::QuestionAnswersController < ApplicationController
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
    

    # def create
    #   @question_answer = QuestionAnswer.new(question_answer_params)
    #   # Ensure option_ids is an array if present
    #   @question_answer.option_ids = params.dig(:question_answer, :option_ids)&.reject(&:blank?) || []

    #   if @question_answer.save
    #     flash[:success] = "Answer saved successfully"
    #     redirect_to admin_form_path(@form) # Redirect to form details page
    #   else
    #     flash[:error] = "Failed to save answer"
    #     render :new, status: :unprocessable_entity
    #   end
    # end

    private

    def set_form
      @form = Form.find_by(id: params[:form_id])
      redirect_to admin_forms_path, alert: "Form not found." unless @form
    end

    def set_question
      @question = @form.questions.find_by(id: params[:question_id])
      redirect_to admin_form_path(@form), alert: "Question not found." unless @question
    end

    # def question_answer_params
    #   params.require(:question_answer).permit(:form_submit_id, :question_id, :answer_text, :additional_remark, option_ids: [])
    # end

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

















# module Admin
#   class QuestionAnswersController < ApplicationController
#     before_action :set_form
#     before_action :set_question, only: [:new, :create]

#     def new
#       @question_answer = QuestionAnswer.new
#       @question = Question.find(params[:question_id]) # Fetching question
#       @form_submit = FormSubmit.find(params[:form_submit_id]) # Fetching form submission
#     end
#     # def new
#     #   @answer = @question.question_answers.build
#     # end

#     # def create
#     #   @answer = @question.question_answers.build(answer_params)

#     #   if @answer.save
#     #     redirect_to admin_form_path(@form), notice: 'Feedback submitted successfully.'
#     #   else
#     #     render :new, status: :unprocessable_entity
#     #   end
#     # end


#     def create
#       @question_answer = QuestionAnswer.new(question_answer_params)
    
#       # Ensure option_ids is stored as an array if present
#       if params[:question_answer][:option_ids].present?
#         @question_answer.option_ids = params[:question_answer][:option_ids].reject(&:blank?) # Remove empty values
#       end
    
#       if @question_answer.save
#         flash[:success] = "Answer saved successfully"
#         redirect_to some_path # Redirect to the appropriate page
#       else
#         flash[:error] = "Failed to save answer"
#         render :new
#       end
#     end
    
#     private

#     def set_form
#       if params[:form_id].present?
#         @form = Form.find_by(id: params[:form_id])
#         redirect_to admin_forms_path, alert: "Form not found." unless @form
#       else
#         redirect_to admin_forms_path, alert: "Missing form ID."
#       end
#     end

#     def set_question
#       @question = @form.questions.find_by(id: params[:question_id])
#       redirect_to admin_form_path(@form), alert: "Question not found." unless @question
#     end

#     # def answer_params
#     #   params.require(:question_answer).permit(:question_id, :answer_text)
#     # end

#     def question_answer_params
#       params[:question_answer] ||= {}  # Ensure params exists
#       params.require(:question_answer).permit(:form_submit_id, :question_id, :answer_text, :additional_remark, option_ids: [])
#     end
    
#   end
# end




