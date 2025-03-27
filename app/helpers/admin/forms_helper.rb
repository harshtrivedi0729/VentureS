module Admin::FormsHelper
  def form_builder_for(question, form)
    form_with(model: question, url: admin_form_questions_path(form), local: true) do |f|
      render 'admin/forms/question_fields', f: f
    end
  end
end
