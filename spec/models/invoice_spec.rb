require 'rails_helper'

RSpec.describe Invoice, type: :model do
  let(:contract) do
    create(:contract,
      amount: 1000,
      remaining_amount: 1000,
      status: "active",
      start_date: Date.today,
      end_date: 1.month.from_now
    )
  end

  describe "validations" do
    it "is valid with valid attributes" do
      invoice = build(:invoice, amount: 500, due_date: Date.tomorrow, contract: contract)
      expect(invoice).to be_valid
    end

    it "is invalid without an amount" do
      invoice = build(:invoice, amount: nil, contract: contract)
      expect(invoice).not_to be_valid
      expect(invoice.errors[:amount]).to include("must be greater than 0")
    end

    it "is invalid if amount exceeds remaining contract amount" do
      invoice = build(:invoice, amount: 1500, contract: contract)
      expect(invoice).not_to be_valid
      expect(invoice.errors[:amount]).to include("exceeds the remaining contract amount")
    end

    it "is invalid if contract is not active" do
      inactive_contract = create(:contract, status: "completed")
      invoice = build(:invoice, contract: inactive_contract)
      expect(invoice).not_to be_valid
      expect(invoice.errors[:contract]).to include("must be active to create an invoice")
    end

    it "is invalid without a due_date" do
      invoice = build(:invoice, due_date: nil, contract: contract)
      expect(invoice).not_to be_valid
      expect(invoice.errors[:due_date]).to include("can't be blank")
    end

    it "is invalid if due_date is outside contract period" do
      invoice = build(:invoice, due_date: 2.months.from_now, contract: contract)
      expect(invoice).not_to be_valid
      expect(invoice.errors[:due_date]).to include("must be within the contract period")
    end
  end

  describe "callbacks" do
    it "sets default status before create" do
      invoice = build(:invoice, contract: contract, status: nil)
      invoice.save
      expect(invoice.status).to eq(0) # default is pending
    end

    it "updates contract.remaining_amount after create" do
      expect {
        create(:invoice, amount: 300, contract: contract, due_date: Date.tomorrow)
      }.to change { contract.reload.remaining_amount }.from(1000).to(700)
    end
  end

  describe "#status_class" do
    it "returns correct class for pending status" do
      invoice = build(:invoice, status: 0)
      expect(invoice.status_class).to eq("badge bg-warning")
    end

    it "returns correct class for paid status" do
      invoice = build(:invoice, status: 1)
      expect(invoice.status_class).to eq("badge bg-success")
    end

    it "returns correct class for cancelled status" do
      invoice = build(:invoice, status: 2)
      expect(invoice.status_class).to eq("badge bg-danger")
    end

    it "returns secondary class for unknown status" do
      invoice = build(:invoice, status: 999)
      expect(invoice.status_class).to eq("badge bg-secondary")
    end
  end
end
