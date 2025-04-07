module FormConcern
  extend ActiveSupport::Concern

  included do
    before_action :set_form, only: %i[show edit update destroy approve reject submit_form]
    before_action :load_contracts, only: %i[new]
    before_action :build_nested_question_and_option, only: %i[new]
  end

  private

  def set_form
    @form = Form.find(params[:id])
  end

  def load_contracts
    @contracts = Contract.all
  end

  def build_nested_question_and_option
    @form ||= Form.new
    @form.questions.build unless @form.questions.any?
    @form.questions.first.options.build unless @form.questions.first.options.any?
  end

  def handle_form_submission
    @form = Form.find(params[:id])
    @form_submit = FormSubmit.create!(form_id: @form.id, user_id: current_user.id, contract_id: @form.contract_id)

    errors = []

    if params[:form].present? && params[:form][:questions_attributes].present?
      params[:form][:questions_attributes].each do |question_param|
        question_id = question_param[:question_id]
        question = @form.questions.find_by(id: question_id)

        next unless question

        case question.question_type.name
        when "Text"
          if question_param[:answer_text].present?
            QuestionAnswer.create!(form_submit_id: @form_submit.id, question_id: question.id, answer_text: question_param[:answer_text])
          else
            errors << "Question '#{question.question_text}' is mandatory to answer."
          end

        when "Checkbox"
          if question_param[:option_ids].present?
            QuestionAnswer.create!(form_submit_id: @form_submit.id, question_id: question.id, options_id: question_param[:option_ids])
          else
            errors << "Question '#{question.question_text}' is mandatory to answer."
          end

        when "Selection", "Radio Button"
          option_id = question_param[:option_ids]&.[](question_param[:question_id]) || question_param[:option_ids]
          if option_id.present?
            QuestionAnswer.create!(form_submit_id: @form_submit.id, question_id: question.id, option_id: option_id)
          else
            errors << "Question '#{question.question_text}' is mandatory to answer."
          end
        end
      end
    else
      errors << "You must answer all questions before submitting."
    end

    errors
  end
end
