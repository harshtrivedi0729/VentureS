class Contract < ApplicationRecord
  has_many :invoices, dependent: :destroy
  has_many :forms, dependent: :destroy
  belongs_to :user
  # Define allowed statuses
  STATUSES = [ "active", "pending", "completed", "cancelled" ].freeze

  # Validations
  validates :title, :description, :client_name, :amount, :start_date, :end_date, :status, presence: true
  validates :amount, numericality: { greater_than: 0 }
  validates :remaining_amount, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: STATUSES }

  before_create :set_remaining_amount

  # Scope to get active contracts
  scope :active, -> { where(status: "active") }
  scope :nearing_expiry, -> { where("end_date <= ?", 7.days.from_now) }
  

  # Method to check if contract is fully paid
  def update_status_if_fully_paid
    if active? && total_paid_amount >= amount
      update(status: "completed")
    end
  end

  # Calculate total amount paid via invoices
  def total_paid_amount
    invoices.sum(:amount)
  end

  # Ransack attributes for searching
  def self.ransackable_attributes(auth_object = nil)
    %w[amount created_at description id title updated_at client_name remaining_amount status]
  end

  private

  def set_remaining_amount
    self.remaining_amount = amount
  end

  def active?
    status == "active"
  end
end
