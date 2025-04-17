require 'rails_helper'

RSpec.describe Form, type: :model do
  # Associations
  it { should belong_to(:created_by).class_name('User') }
  it { should belong_to(:contract) }
  it { should have_many(:questions).dependent(:destroy) }
  it { should have_one(:form_approval).dependent(:destroy) }
  it { should have_many(:form_submits).dependent(:destroy) }

  # Nested attributes
  it { should accept_nested_attributes_for(:questions).allow_destroy(true) }

  # Validations
  it { should validate_presence_of(:title) }
  it { should validate_presence_of(:form_type) }
  it { should validate_presence_of(:contract_id) }
  it { should validate_presence_of(:status) }

  it {
    should validate_inclusion_of(:status)
      .in_array(%w[pending approved rejected])
  }

  # Custom methods
  describe '#approve!' do
    let(:form) { create(:form, status: 'pending') }

    it 'updates the status to approved' do
      form.approve!
      expect(form.status).to eq('approved')
    end
  end

  describe '#reject!' do
    let(:form) { create(:form, status: 'pending') }

    it 'updates the status to rejected' do
      form.reject!
      expect(form.status).to eq('rejected')
    end
  end
end
