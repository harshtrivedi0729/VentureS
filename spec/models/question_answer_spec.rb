require 'rails_helper'

RSpec.describe QuestionAnswer, type: :model do
  # Associations
  it { should belong_to(:form_submit) }
  it { should belong_to(:question) }
  it { should belong_to(:option).optional }

  it {
    should have_many(:options)
      .class_name("Option")
      .with_foreign_key("id")
  }

  # Validations
  it { should validate_presence_of(:form_submit) }
  it { should validate_presence_of(:question) }
end
