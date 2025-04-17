class Invoice < ApplicationRecord
  belongs_to :contract

  STATUSES = {
    0 => "pending",
    1 => "paid",
    2 => "cancelled"
  }.freeze

  # Validations
  validates :amount, presence: true, numericality: { greater_than: 0, message: "must be greater than 0" }
  validates :due_date, presence: true
  validates :status, presence: true
  validate :amount_should_not_exceed_contract_remaining
  validate :due_date_within_contract_period
  validate :contract_must_be_active

  # Callbacks
  before_validation :set_default_status, on: :create
  before_create :set_default_status
  after_create :update_contract_remaining_amount

  # Helper method to apply Bootstrap classes based on status
  # def status_class
  #   case status
  #   when "pending"
  #     "badge bg-warning"
  #   when "completed"
  #     "badge bg-success"
  #   when "cancelled"
  #     "badge bg-danger"
  #   else
  #     "badge bg-secondary"
  #   end
  # end

  def status_class
    case STATUSES[status]
    when "pending"
      "badge bg-warning"
    when "paid"
      "badge bg-success"
    when "cancelled"
      "badge bg-danger"
    else
      "badge bg-secondary"
    end
  end

  private

  # Ensures the invoice starts with a default status of "pending"
  def set_default_status
    self.status ||= 0  # Ensure integer, not string
  end

  # Prevents invoice amount from exceeding the contract's remaining balance
  def amount_should_not_exceed_contract_remaining
    return unless contract.present? && amount.present?

    if contract.remaining_amount < amount
      errors.add(:amount, "exceeds the remaining contract amount")
    end
  end

  # Ensures an invoice can only be created for an active contract
  def contract_must_be_active
    if contract.present? && contract.status != "active"
      errors.add(:contract, "must be active to create an invoice")
    end
  end

  # Updates the remaining contract amount when an invoice is created
  def update_contract_remaining_amount
    return unless contract.present?
    contract.update(remaining_amount: contract.remaining_amount - amount)
  end

  # Ensures the due date falls within the contract period
  def due_date_within_contract_period
    return unless due_date.present? && contract.present?

    if contract.start_date.present? && contract.end_date.present?
      if due_date < contract.start_date || due_date > contract.end_date
        errors.add(:due_date, "must be within the contract period")
      end
    else
      errors.add(:due_date, "cannot be validated because contract dates are missing")
    end
  end
end