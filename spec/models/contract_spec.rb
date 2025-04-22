require 'rails_helper'

RSpec.describe Contract, type: :model do
  let(:user) { create(:user) }
  let(:current_year) { Date.current.year }

  describe 'associations' do
    it { should belong_to(:user) }
    it { should have_many(:invoices).dependent(:destroy) }
    it { should have_many(:forms).dependent(:destroy) }
  end

  describe 'validations' do
    subject { build(:contract, user: user) }

    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:description) }
    it { should validate_presence_of(:client_name) }
    it { should validate_presence_of(:amount) }
    it { should validate_presence_of(:start_date) }
    it { should validate_presence_of(:end_date) }
    it { should validate_presence_of(:status) }

    it { should validate_numericality_of(:amount).is_greater_than(0) }
    it { should validate_numericality_of(:remaining_amount).is_greater_than_or_equal_to(0) }

    it 'validates inclusion of status in STATUSES' do
      should validate_inclusion_of(:status).in_array(Contract::STATUSES)
    end
  end

  describe 'callbacks' do
    # it 'sets remaining_amount before create' do
    #   contract = build(:contract, amount: 5000, remaining_amount: nil, user: user)
    #   contract.save!
    #   expect(contract.remaining_amount).to eq(5000)
    # end

    it 'sets remaining_amount before create' do
      contract = build(:contract, amount: 5000, remaining_amount: nil, user: user)
      contract.save!
      expect(contract.remaining_amount).to eq(5000)
    end
    
    it 'marks contract as completed if fully paid before save' do
      contract = create(:contract, amount: 1000, user: user)
      create(:invoice, amount: 1000, contract: contract)
      contract.reload.save!
      expect(contract.status).to eq("completed")
    end
  end

  describe '#total_paid_amount' do
    it 'returns sum of invoice amounts' do
      contract = create(:contract, amount: 5000, user: user)
      create(:invoice, amount: 1000, contract: contract)
      create(:invoice, amount: 2000, contract: contract)
      expect(contract.total_paid_amount).to eq(3000)
    end
  end

  describe '#active?' do
    it 'returns true if status is active' do
      contract = build(:contract, status: 'active', user: user)
      expect(contract.active?).to be true
    end
  end

  describe '#completed?' do
    it 'returns true if status is completed' do
      contract = build(:contract, status: 'completed', user: user)
      expect(contract.completed?).to be true
    end
  end

  describe '#allow_invoice_creation?' do
    it 'returns false if contract is completed' do
      contract = build(:contract, status: 'completed', user: user)
      expect(contract.allow_invoice_creation?).to be false
    end
  end

  describe '#update_status_if_fully_paid' do
    it 'updates status to completed if fully paid' do
      contract = create(:contract, amount: 1000, status: 'active', user: user)
      create(:invoice, amount: 1000, contract: contract)
      contract.update_status_if_fully_paid
      expect(contract.reload.status).to eq('completed')
    end
  end

  describe '.ransackable_attributes' do
    it 'returns correct list of ransackable attributes' do
      expect(Contract.ransackable_attributes).to match_array(
        %w[amount created_at description id title updated_at client_name remaining_amount status]
      )
    end
  end

  describe '#check_if_fully_paid_and_complete' do
    let(:user) { create(:user) }

    context 'when contract is active and fully paid' do
      it 'updates status to completed' do
        contract = create(:contract, user: user, amount: 1000.0, status: 'active')
        create(:invoice, contract: contract, amount: 1000.0)

        contract.reload
        expect(contract.status).to eq('completed')
      end
    end

    context 'when contract is active and partially paid' do
      it 'does not update status to completed' do
        contract = create(:contract, user: user, amount: 1000.0, status: 'active')
        create(:invoice, contract: contract, amount: 500.0)

        contract.reload
        expect(contract.status).to eq('active')
      end
    end
  end

  describe 'callbacks' do
    it 'sets remaining_amount before create' do
      contract = build(:contract, amount: 1500)
      contract.save!
      expect(contract.remaining_amount).to eq(contract.amount)
    end
  end

  

  context 'validations' do
    it 'is invalid if start_date has a year with less than 4 digits' do
      contract = build(:contract, start_date: Date.new(123, 1, 1))
      expect(contract).not_to be_valid
      expect(contract.errors[:start_date]).to include("must have a 4-digit year")
    end

    it 'is invalid if start_date is before the current year' do
      contract = build(:contract, start_date: Date.new(current_year - 1, 1, 1))
      expect(contract).not_to be_valid
      expect(contract.errors[:start_date]).to include("year must be current year or later")
    end

    it 'is invalid if end_date has a year with less than 4 digits' do
      contract = build(:contract, end_date: Date.new(123, 12, 31))
      expect(contract).not_to be_valid
      expect(contract.errors[:end_date]).to include("must have a 4-digit year")
    end

    it 'is invalid if end_date is before the current year' do
      contract = build(:contract, end_date: Date.new(current_year - 1, 12, 31))
      expect(contract).not_to be_valid
      expect(contract.errors[:end_date]).to include("year must be current year or later")
    end

    it 'is invalid if end_date is on or before start_date' do
      start_date = Date.current + 10.days
      end_date = start_date
      contract = build(:contract, start_date: start_date, end_date: end_date)
      expect(contract).not_to be_valid
      expect(contract.errors[:end_date]).to include("must be after the start date")
    end

    it 'is valid with correct start_date and end_date' do
      start_date = Date.current + 1.day
      end_date = start_date + 10.days
      contract = build(:contract, start_date: start_date, end_date: end_date)
      expect(contract).to be_valid
    end
  end
end
