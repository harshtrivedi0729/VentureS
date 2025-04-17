FactoryBot.define do
  factory :invoice do
    contract
    amount { 100 }
    due_date { Date.today + 7.days }
    status { 0 }
  end
end


