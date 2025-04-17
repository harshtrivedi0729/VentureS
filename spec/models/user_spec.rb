require 'rails_helper'

RSpec.describe User, type: :model do
  it "is valid with valid attributes" do
    user = build(:user)
    expect(user).to be_valid
  end

  it "is invalid without an email" do
    user = build(:user, email: nil)
    expect(user).not_to be_valid
  end
end


RSpec.describe User, type: :model do
  describe "validations" do
    subject { build(:user) }

    it { should validate_presence_of(:name) }
    it { should validate_length_of(:name).is_at_least(3).is_at_most(50) }

    it { should validate_presence_of(:phone) }
    it { should validate_length_of(:phone).is_equal_to(10) }
    # it { should validate_uniqueness_of(:phone) }
    it { should validate_uniqueness_of(:phone).case_insensitive }

    it { should validate_presence_of(:company_name) }
    it { should validate_presence_of(:address) }

    it { should validate_presence_of(:role) }
    it {
      should validate_inclusion_of(:role).in_array(User::ROLES)
        .with_message("Invalid role selected")
    }


    it "validates password complexity" do
      user = build(:user, password: "pass123")
      expect(user).not_to be_valid
      expect(user.errors[:password]).to include(
        "must be at least 8 characters long and include at least one uppercase letter, one lowercase letter, one number, and one special character (@$!%*?&)"
      )
    end
  end

  describe "defaults" do
    it "sets status to 'pending' after initialization" do
      user = User.new
      expect(user.status).to eq("pending")
    end
  end

  describe "role methods" do
    it "identifies accountant?" do
      user = build(:user, role: "Accountant")
      expect(user.accountant?).to be true
    end

    it "identifies sales_head?" do
      user = build(:user, role: "Sales-Head")
      expect(user.sales_head?).to be true
    end

    it "identifies sales?" do
      user = build(:user, role: "Sales")
      expect(user.sales?).to be true
    end
  end

  describe "#active_for_authentication?" do
    it "returns true if status is approved" do
      user = build(:user, status: "approved")
      expect(user.active_for_authentication?).to be true
    end

    it "returns false if status is pending" do
      user = build(:user, status: "pending")
      expect(user.active_for_authentication?).to be false
    end
  end

  describe "#inactive_message" do
    it "returns :not_approved for pending users" do
      user = build(:user, status: "pending")
      expect(user.inactive_message).to eq(:not_approved)
    end

    it "returns :rejected for rejected users" do
      user = build(:user, status: "rejected")
      expect(user.inactive_message).to eq(:rejected)
    end
  end

  describe "#generate_otp and #authenticate_otp" do
    it "generates a 6-digit OTP" do
      user = build(:user)
      user.generate_otp
      expect(user.otp_code).to match(/\A\d{6}\z/)
      expect(user.otp_sent_at).to be_within(1.second).of(Time.current)
    end

    it "authenticates OTP if valid and not expired" do
      user = build(:user)
      user.generate_otp
      expect(user.authenticate_otp(user.otp_code)).to be true
    end

    it "does not authenticate if OTP expired" do
      user = build(:user, otp_code: "123456", otp_sent_at: 15.minutes.ago)
      expect(user.authenticate_otp("123456")).to be false
    end

    it "does not authenticate if OTP is wrong" do
      user = build(:user)
      user.generate_otp
      expect(user.authenticate_otp("wrong")).to be false
    end
  end
end
