require 'rails_helper'
require 'cancan/matchers'

RSpec.describe Ability, type: :model do
  subject(:ability) { Ability.new(user) }

  let(:contract) { create(:contract, user: sales_user) }
  let(:form)     { create(:form, status: "approved", contract: contract, created_by: sales_head_user) }
  let(:invoice)  { create(:invoice, contract: contract) }

  let(:accountant_user)   { create(:user, role: "Accountant") }
  let(:sales_head_user)   { create(:user, role: "Sales-Head") }
  let(:sales_user)        { create(:user, role: "Sales") }
  let(:other_contract)    { create(:contract) }
  let(:other_invoice)     { create(:invoice, contract: other_contract) }

  context "when user is an Accountant (Super Admin)" do
    let(:user) { accountant_user }

    it { is_expected.to be_able_to(:manage, :all) }
    it { is_expected.to be_able_to(:approve, Form.new(status: "pending")) }
  end

  context "when user is a Sales-Head" do
    let(:user) { sales_head_user }

    it { is_expected.to be_able_to(:read, Contract) }
    it { is_expected.to be_able_to(:manage, Invoice) }
    it { is_expected.to be_able_to(:create, Form) }
    it { is_expected.to be_able_to(:read, form) }
    it { is_expected.not_to be_able_to(:approve, Form.new(status: "pending")) }
  end

  context "when user is a Sales" do
    let(:user) { sales_user }

    it { is_expected.to be_able_to(:read, Contract) }
    
    it "can read own contract's invoices" do
      expect(ability).to be_able_to(:read, invoice)
    end

    it "cannot read other users' invoices" do
      expect(ability).not_to be_able_to(:read, other_invoice)
    end

    it { is_expected.to be_able_to(:read, form) }
    it { is_expected.to be_able_to(:submit_form, form) }
  end

  context "when user is not present" do
    let(:user) { nil }

    it { is_expected.not_to be_able_to(:read, Contract) }
    it { is_expected.not_to be_able_to(:manage, Invoice) }
  end
end
