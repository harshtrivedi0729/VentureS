FactoryBot.define do
  factory :form do
    title { "Customer Feedback" }
    form_type { "daily" }
    status { "pending" }
    association :contract
    association :created_by, factory: :user
  end
end