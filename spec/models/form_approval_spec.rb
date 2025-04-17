require 'rails_helper'

RSpec.describe FormApproval, type: :model do
  # Associations
  it { should belong_to(:form) }
  it { should belong_to(:approved_by).class_name('User') }

  # Validations
  it { should validate_inclusion_of(:status).in_array(%w[approved rejected]) }
end
