module Admin::FormsHelper
  def form_builder_for(question, form)
    form_with(model: question, url: admin_form_questions_path(form), local: true) do |f|
      render 'admin/forms/question_fields', f: f
    end
  end

  def render_form_input(f, question)
    html = ''.html_safe
    html << f.hidden_field(:questions_attributes, name: "form[questions_attributes][][question_id]", value: question.id)

    case question.question_type_id.to_i
    when 1
      html << f.text_field(:answer_text,
        class: "form-control bg-white border-secondary required-text",
        name: "form[questions_attributes][][answer_text]",
        data: { question_id: question.id },
        required: question.is_required
      )
      html << content_tag(:div, "You have to answer this question.", class: "invalid-feedback")

    when 4
      html << f.select(:option_ids,
        question.options.map { |o| [o.option_text, o.id] },
        { include_blank: I18n.t('forms.select') },
        class: "form-select bg-white border-secondary required-select",
        name: "form[questions_attributes][][option_ids]",
        data: { question_id: question.id },
        required: question.is_required
      )
      html << content_tag(:div, "You must select an option.", class: "invalid-feedback")

    when 5
      html << content_tag(:div, class: "checkbox-group border p-2 rounded", data: { question_id: question.id }) do
        question.options.map do |option|
          content_tag(:div, class: "form-check") do
            f.check_box(:option_ids, {
              multiple: true,
              class: "form-check-input required-checkbox",
              name: "form[questions_attributes][][option_ids][]",
              data: { question_id: question.id }
            }, option.id, nil) +
            content_tag(:label, option.option_text, class: "form-check-label")
          end
        end.join.html_safe +
        content_tag(:div, "Please select at least one option.", class: "invalid-feedback d-none")
      end

    when 6
      html << content_tag(:div, class: "radio-group border p-2 rounded", data: { question_id: question.id }) do
        question.options.each_with_index.map do |option, index|
          content_tag(:div, class: "form-check") do
            f.radio_button(:option_ids, option.id, {
              name: "form[questions_attributes][][option_ids][#{question.id}]",
              class: "form-check-input required-radio",
              id: "question_#{question.id}_option_#{option.id}",
              value: option.id,
              data: { question_id: question.id },
              required: question.is_required && index == 0
            }) +
            label_tag("question_#{question.id}_option_#{option.id}", option.option_text, class: "form-check-label")
          end
        end.join.html_safe +
        content_tag(:div, "Please select one option.", class: "invalid-feedback d-none")
      end
    end

    html
  end
end
























# module Admin::FormsHelper
#   def form_builder_for(question, form)
#     form_with(model: question, url: admin_form_questions_path(form), local: true) do |f|
#       render 'admin/forms/question_fields', f: f
#     end
#   end
# end