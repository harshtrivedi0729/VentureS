require 'rails_helper'

RSpec.describe FormSubmit, type: :model do
  # Associations
  it { should belong_to(:form) }
  it { should belong_to(:user) }
  it { should belong_to(:contract) }

  it { should have_many(:question_answers).dependent(:destroy) }
  it { should have_many(:answers).through(:question_answers).source(:option) }
  it { should have_many(:questions).through(:form) }

  # Nested attributes
  it { should accept_nested_attributes_for(:questions).allow_destroy(true) }

  # Validations
  it { should validate_presence_of(:form) }
  it { should validate_presence_of(:user) }
  it { should validate_presence_of(:contract) }
end
