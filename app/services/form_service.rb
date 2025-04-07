class FormService
  def initialize(form, user, params)
    @form = form
    @user = user
    @params = params
    @errors = []
  end

  attr_reader :errors

  def submit
    form_submit = FormSubmit.create!(form_id: @form.id, user_id: @user.id, contract_id: @form.contract_id)

    if @params[:form].present? && @params[:form][:questions_attributes].present?
      @params[:form][:questions_attributes].each do |question_param|
        question_id = question_param[:question_id]
        question = @form.questions.find_by(id: question_id)

        if question
          case question.question_type.name
          when "Text"
            handle_text(question, question_param, form_submit)
          when "Checkbox"
            handle_checkbox(question, question_param, form_submit)
          when "Selection"
            handle_selection(question, question_param, form_submit)
          when "Radio Button"
            handle_radio_button(question, question_param, form_submit)
          end
        end
      end
    else
      @errors << "You must answer all questions before submitting."
    end

    @errors.empty?
  end

  private

  def handle_text(question, param, form_submit)
    if param[:answer_text].present?
      QuestionAnswer.create!(form_submit_id: form_submit.id, question_id: question.id, answer_text: param[:answer_text])
    else
      @errors << "Question '#{question.question_text}' is mandatory to answer."
    end
  end

  def handle_checkbox(question, param, form_submit)
    if param[:option_ids].present?
      QuestionAnswer.create!(form_submit_id: form_submit.id, question_id: question.id, options_id: param[:option_ids])
    else
      @errors << "Question '#{question.question_text}' is mandatory to answer."
    end
  end

  def handle_selection(question, param, form_submit)
    if param[:option_ids].present?
      QuestionAnswer.create!(form_submit_id: form_submit.id, question_id: question.id, option_id: param[:option_ids])
    else
      @errors << "Question '#{question.question_text}' is mandatory to answer."
    end
  end

  def handle_radio_button(question, param, form_submit)
    option_id = param[:option_ids]&.[](param[:question_id])
    if option_id.present?
      QuestionAnswer.create!(form_submit_id: form_submit.id, question_id: question.id, option_id: option_id)
    else
      @errors << "Question '#{question.question_text}' is mandatory to answer."
    end
  end
end
