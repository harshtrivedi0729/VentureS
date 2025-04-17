FactoryBot.define do
  factory :option do
    option_text { "Option A" }
    association :question
  end
end
