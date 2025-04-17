FactoryBot.define do
  factory :question_answer do
    association :form_submit
    association :question
    answer_text { "Sample answer" }
    additional_remark { "Some remarks" }
  end
end
