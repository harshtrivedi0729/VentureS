FactoryBot.define do
  factory :form_submit do
    association :form
    association :user
    association :contract
  end
end
