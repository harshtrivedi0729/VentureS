class Invoice < ApplicationRecord
  belongs_to :contract

  # Define status as an enum with integer values
  # enum status: { pending: 0, completed: 1, cancelled: 2 }

    # Define statuses manually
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
  before_create :set_default_status
  after_create :update_contract_remaining_amount

  # Helper method to apply Bootstrap classes based on status
  def status_class
    case status
    when "pending"
      "badge bg-warning"
    when "completed"
      "badge bg-success"
    when "cancelled"
      "badge bg-danger"
    else
      "badge bg-secondary"
    end
  end

  private

  # Ensures the invoice starts with a default status of "pending"
  # def set_default_status
  #   self.status ||= "pending"
  # end

  # Ensures the invoice starts with a default status of "pending"
  def set_default_status
    self.status ||= 0  # ✅ Ensure integer, not string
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








# ------------------------------------------------------------------------------






# class Invoice < ApplicationRecord
#   belongs_to :contract

#   # Define status as an enum with integer values
#   enum status: { pending: 0, completed: 1, cancelled: 2 }  # ✅ Correct way

#   validates :amount, presence: true, numericality: { greater_than: 0, message: "must be greater than 0" }
#   validates :due_date, presence: true
#   validates :status, presence: true
#   validate :amount_should_not_exceed_contract_remaining
#   validate :due_date_within_contract_period
#   validate :contract_must_be_active

#   after_create :update_contract_remaining_amount

#   # Helper method to apply Bootstrap classes based on status
#   def status_class
#     case status
#     when "pending"
#       "badge bg-warning"
#     when "completed"
#       "badge bg-success"
#     when "cancelled"
#       "badge bg-danger"
#     else
#       "badge bg-secondary"
#     end
#   end

#   private

#   def amount_should_not_exceed_contract_remaining
#     if contract.remaining_amount < amount
#       errors.add(:amount, "exceeds the remaining contract amount")
#     end
#   end

#   def contract_must_be_active
#     if contract.present? && contract.status != "active"
#       errors.add(:contract, "must be active to create an invoice")
#     end
#   end

#   def update_contract_remaining_amount
#     contract.update(remaining_amount: contract.remaining_amount - amount)
#   end

#   def due_date_within_contract_period
#     if due_date.present? && contract.present? && contract.start_date.present? && contract.end_date.present?
#       if due_date < contract.start_date || due_date > contract.end_date
#         errors.add(:due_date, "must be within the contract period")
#       end
#     else
#       errors.add(:due_date, "cannot be validated because contract dates are missing")
#     end
#   end
# end






# class Invoice < ApplicationRecord
#   belongs_to :contract

#   # Define status as an enum with integer values
#   # enum status: { pending: 0, completed: 1, cancelled: 2 }

#   validates :amount, presence: true, numericality: { greater_than: 0, message: "must be greater than 0" }
#   validates :due_date, presence: true
#   validates :status, presence: true
#   validate :amount_should_not_exceed_contract_remaining
#   validate :due_date_within_contract_period
#   validate :contract_must_be_active

#   after_create :update_contract_remaining_amount

#   private

#   def amount_should_not_exceed_contract_remaining
#     if contract.remaining_amount < amount
#       errors.add(:amount, "exceeds the remaining contract amount")
#     end
#   end

#   def contract_must_be_active
#     if contract.present? && contract.status != "active"
#       errors.add(:contract, "must be active to create an invoice")
#     end
#   end

#   def update_contract_remaining_amount
#     contract.update(remaining_amount: contract.remaining_amount - amount)
#   end

#   def due_date_within_contract_period
#     if due_date.present? && contract.present? && contract.start_date.present? && contract.end_date.present?
#       if due_date < contract.start_date || due_date > contract.end_date
#         errors.add(:due_date, "must be within the contract period")
#       end
#     else
#       errors.add(:due_date, "cannot be validated because contract dates are missing")
#     end
#   end
# end



# ----------------------------------------------------------------------------------------------------

# class Invoice < ApplicationRecord
#   belongs_to :contract

#   validates :amount, presence: true, numericality: { greater_than: 0 }
#   validates :due_date, presence: true
#   validates :status, presence: true
#   validate :amount_should_not_exceed_contract_remaining

#   after_create :update_contract_remaining_amount

#   # Custom Validation for Contract Status
#   validate :contract_must_be_active

#   private

#   def amount_should_not_exceed_contract_remaining
#     if contract.remaining_amount < amount
#       errors.add(:amount, "exceeds the remaining contract amount")
#     end
#   end

#   def update_contract_remaining_amount
#     contract.update(remaining_amount: contract.remaining_amount - amount)
#   end

#   def contract_must_be_active
#     if contract.present? && contract.status != "active"
#       errors.add(:contract, "must be active to create an invoice")
#     end
#   end
# end






# ------------------------------------------------------------






# class Invoice < ApplicationRecord
#   belongs_to :contract

#   # Define status as an enum with integer values
#   enum status: { pending: 0, completed: 1, overdue: 2 }

#   validates :amount, presence: true, numericality: { greater_than: 0, message: "must be greater than 0" }
#   validates :due_date, presence: true
#   validates :status, presence: true
#   validate :amount_should_not_exceed_contract_remaining
#   validate :due_date_within_contract_period
#   validate :contract_must_be_active

#   after_create :update_contract_remaining_amount

#   private

#   def amount_should_not_exceed_contract_remaining
#     if contract.remaining_amount < amount
#       errors.add(:amount, "exceeds the remaining contract amount")
#     end
#   end

#   def contract_must_be_active
#     if contract.present? && contract.status != "active"
#       errors.add(:contract, "must be active to create an invoice")
#     end
#   end

#   def update_contract_remaining_amount
#     contract.update(remaining_amount: contract.remaining_amount - amount)
#   end

#   def due_date_within_contract_period
#     if due_date.present? && contract.present? && contract.start_date.present? && contract.end_date.present?
#       if due_date < contract.start_date || due_date > contract.end_date
#         errors.add(:due_date, "must be within the contract period")
#       end
#     else
#       errors.add(:due_date, "cannot be validated because contract dates are missing")
#     end
#   end
# end









# -----------------------------------------------------------------------------------------------------------------









# class Invoice < ApplicationRecord
#   belongs_to :contract

#   # STATUSES = { "pending" => 0, "completed" => 1, "overdue" => 2 }
#   # enum status: { pending: 0, completed: 1, overdue: 2 }
#   # Manually map integers to string values
#   # STATUS_MAPPING = {
#   #   "0" => "pending",
#   #   "1" => "completed",
#   #   "2" => "overdue"
#   # }

#   # STATUS_ENUM = { "pending" => 0, "completed" => 1, "overdue" => 2 }
#   # enum status: STATUS_ENUM

#   # Define status as an enum with integer values
#   # STATUS_ENUM = { pending: 0, completed: 1, cancelled: 2 }
#   # enum status: STATUS_ENUM

#     # Define status as an enum with integer values
#     enum status: { pending: 0, completed: 1, cancelled: 2 }

#   # Define status as an enum
#   # enum status: { pending: "pending", completed: "completed", cancelled: "cancelled" }


#   before_save :convert_status_to_string

#   validates :amount, presence: true, numericality: { greater_than: 0, message: "must be greater than 0" }
#   validates :due_date, presence: true
#   validates :status, presence: true
#   validate :amount_should_not_exceed_contract_remaining
#   validate :due_date_within_contract_period


#   # def convert_status_to_string
#   #   self.status = status.to_s
#   # end


#   def status_number
#     STATUS_ENUM[status] || 0
#   end

#   def status_number=(value)
#     self.status = STATUS_ENUM.key(value)
#   end

#   # def status_enum
#   #   STATUS_MAPPING.invert
#   # end

#   after_create :update_contract_remaining_amount

#   # Custom Validation for Contract Status
#   validate :contract_must_be_active

#   # Getter for status
#   # def status
#   #   STATUSES.key(read_attribute(:status)) || "pending"
#   # end

#   # Setter for status
#   # def status=(value)
#   #   write_attribute(:status, STATUSES[value.to_s])
#   # end
  
#   private

#   def amount_should_not_exceed_contract_remaining
#     if contract.remaining_amount < amount
#       errors.add(:amount, "exceeds the remaining contract amount")
#     end
#   end

#   def contract_must_be_active
#     if contract.present? && contract.status != "active"
#       errors.add(:contract, "must be active to create an invoice")
#     end
#   end

#   def update_contract_remaining_amount
#     contract.update(remaining_amount: contract.remaining_amount - amount)
#   end

#   # def due_date_within_contract_period
#   #   return unless due_date && contract

#   #   if due_date < contract.created_at.to_date
#   #     errors.add(:due_date, "must be on or after the contract's start date (#{contract.created_at.to_date})")
#   #   end

#   #   if contract.close_date && due_date > contract.close_date
#   #     errors.add(:due_date, "must be on or before the contract's end date (#{contract.close_date})")
#   #   end
#   # end

#   # def due_date_within_contract_period
#   #   if due_date.present? && (due_date < contract.start_date || due_date > contract.end_date)
#   #     errors.add(:due_date, "must be within the contract period")
#   #   end
#   # end

#   def due_date_within_contract_period
#     if due_date.present? && contract.present? && contract.start_date.present? && contract.end_date.present?
#       if due_date < contract.start_date || due_date > contract.end_date
#         errors.add(:due_date, "must be within the contract period")
#       end
#     else
#       errors.add(:due_date, "cannot be validated because contract dates are missing")
#     end
#   end
  
  
# end
