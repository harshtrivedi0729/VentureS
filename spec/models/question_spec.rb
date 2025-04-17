require 'rails_helper'

RSpec.describe Question, type: :model do
  # Associations
  it { should belong_to(:form) }
  it { should belong_to(:question_type) }

  it { should have_many(:options).dependent(:destroy) }
  it { should have_many(:question_answers).dependent(:destroy) }

  # Nested attributes
  it { should accept_nested_attributes_for(:options).allow_destroy(true) }

  # Validations
  it { should validate_presence_of(:question_text) }
  it { should validate_presence_of(:question_type) }
end
