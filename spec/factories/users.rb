FactoryBot.define do
  factory :user do
    name { "Test User" }
    email { Faker::Internet.unique.email }
    password { "Password@123" }
    phone {  Faker::Number.unique.number(digits: 10).to_s }
    company_name { "Test Company" }
    address { "123 Test Street" }
    city { "Testville" }
    status { "approved" }
    role { "Sales" } 
    
    trait :accountant do
      role { "Accountant" }
    end

    trait :sales_head do
      role { "Sales-Head" }
    end

    trait :sales do
      role { "Sales" }
    end
  end
end



