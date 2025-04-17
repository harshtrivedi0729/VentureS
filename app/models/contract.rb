class Contract < ApplicationRecord
  before_validation :set_remaining_amount, on: :create
  before_save :update_status_if_fully_paid
  has_many :invoices, dependent: :destroy
  has_many :forms, dependent: :destroy
  belongs_to :user
  
  STATUSES = ["active", "pending", "completed", "cancelled"].freeze
  
  # Validations
  validates :title, :description, :client_name, :amount, :start_date, :end_date, :status, presence: true
  validates :amount, numericality: { greater_than: 0 }
  validates :remaining_amount, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: STATUSES }
  validate :start_and_end_date_validation
  
  before_create :set_remaining_amount
  before_save :check_if_fully_paid_and_complete
  
  # Scopes
  scope :active, -> { where(status: "active") }
  scope :nearing_expiry, -> { where("end_date <= ?", 7.days.from_now) }

  def total_paid_amount
    invoices.sum(:amount)
  end

  def active?
    status == "active"
  end

  def completed?
    status == "completed"
  end

  def allow_invoice_creation?
    !completed?
  end

  def update_status_if_fully_paid
    if active? && total_paid_amount >= amount
      update(status: "completed")
    end
  end

  def self.ransackable_attributes(auth_object = nil)
    %w[amount created_at description id title updated_at client_name remaining_amount status]
  end

  private

  # def set_remaining_amount
  #   self.remaining_amount ||= amount
  # end

  def set_remaining_amount
    self.remaining_amount = amount if remaining_amount.blank? && amount.present?
  end

  def check_if_fully_paid_and_complete
    if active? && total_paid_amount >= amount
      self.status = "completed"
    end
  end

  def start_and_end_date_validation
    current_year = Date.current.year

    if start_date.present?
      if start_date.year.to_s.length != 4
        errors.add(:start_date, "must have a 4-digit year")
      elsif start_date.year < current_year
        errors.add(:start_date, "year must be current year or later")
      end
    end

    if end_date.present?
      if end_date.year.to_s.length != 4
        errors.add(:end_date, "must have a 4-digit year")
      elsif end_date.year < current_year
        errors.add(:end_date, "year must be current year or later")
      end
    end

    if start_date.present? && end_date.present? && end_date <= start_date
      errors.add(:end_date, "must be after the start date")
    end
  end
end