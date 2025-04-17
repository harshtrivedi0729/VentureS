FactoryBot.define do
  factory :contract do
    title { "Test Contract" }
    description { "Some description" }
    amount { 1000 }
    remaining_amount { amount } 
    client_name { "Client X" }
    start_date { Date.today }
    end_date { Date.today + 30 }
    status { "active" }
    association :user
  end
end
