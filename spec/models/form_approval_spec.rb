require 'rails_helper'

RSpec.describe FormApproval, type: :model do
  it { should belong_to(:form) }
  it { should belong_to(:approved_by).class_name('User') }

  it { should validate_inclusion_of(:status).in_array(%w[approved rejected]) }
end
