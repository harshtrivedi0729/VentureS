class Contract < ApplicationRecord
  has_many :invoices, dependent: :destroy

  # Define allowed statuses
  STATUSES = ["active", "pending", "completed", "cancelled"].freeze

  # Validations
  validates :title, :description, :client_name, :amount, :start_date, :end_date, :status, presence: true
  validates :amount, numericality: { greater_than: 0 }
  validates :remaining_amount, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: STATUSES }

  before_create :set_remaining_amount

  # Scope to get active contracts
  scope :active, -> { where(status: "active") }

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






































# class Contract < ApplicationRecord
#   has_many :invoices, dependent: :destroy
  
#    # Define allowed statuses
#   STATUSES = ["active", "pending", "completed", "cancelled"]

#   # Ensuring every field is required (cannot be nil or empty)
#   # validates :title, presence: true
#   # validates :description, presence: true
#   # validates :client_name, presence: true
#   validates :title, :description, :client_name, :amount, :start_date, :end_date, presence: true
#   validates :amount, presence: true, numericality: { greater_than: 0 }
#   validates :remaining_amount, numericality: { greater_than_or_equal_to: 0 }
#   validates :status, inclusion: { in: STATUSES }

#   before_create :set_remaining_amount

#   # Scope to get active contracts
#   scope :active, -> { where(status: "active") }

#   # Method to check if contract is fully paid
#   def update_status_if_fully_paid
#     if self.status == "active" && total_paid_amount >= self.amount
#       self.update(status: "completed")
#     endclass Contract < ApplicationRecord
#   has_many :invoices, dependent: :destroy
  
#    # Define allowed statuses
#   STATUSES = ["active", "pending", "completed", "cancelled"]

#   # Ensuring every field is required (cannot be nil or empty)
#   # validates :title, presence: true
#   # validates :description, presence: true
#   # validates :client_name, presence: true
#   validates :title, :description, :client_name, :amount, :start_date, :end_date, presence: true
#   validates :amount, presence: true, numericality: { greater_than: 0 }
#   validates :remaining_amount, numericality: { greater_than_or_equal_to: 0 }
#   validates :status, inclusion: { in: STATUSES }

#   before_create :set_remaining_amount

#   # Scope to get active contracts
#   scope :active, -> { where(status: "active") }

#   # Method to check if contract is fully paid
#   def update_status_if_fully_paid
#     if self.status == "active" && total_paid_amount >= self.amount
#       self.update(status: "completed")
#     end
#   end
  
#   # Calculate total amount paid via invoices
#   def total_paid_amount
#     invoices.sum(:amount)
#   end

#   # Auto-update contract status when all invoices are paid
#   # after_update :check_if_completed

#   def self.ransackable_attributes(auth_object = nil)
#     ["amount", "created_at", "description", "id", "title", "updated_at", "client_name", "remaining_amount"]
#   end

#   private

#   def set_remaining_amount
#     self.remaining_amount = amount
#   end

#   # def check_if_completed
#   #   if self.status == "active" && invoices.sum(:amount) >= self.amount
#   #     self.update(status: "completed")
#   #   end
#   # end
# end


#   end
  
#   # Calculate total amount paid via invoices
#   def total_paid_amount
#     invoices.sum(:amount)
#   end

#   # Auto-update contract status when all invoices are paid
#   # after_update :check_if_completed

#   def self.ransackable_attributes(auth_object = nil)
#     ["amount", "created_at", "description", "id", "title", "updated_at", "client_name", "remaining_amount"]
#   end

#   private

#   def set_remaining_amount
#     self.remaining_amount = amount
#   end

#   # def check_if_completed
#   #   if self.status == "active" && invoices.sum(:amount) >= self.amount
#   #     self.update(status: "completed")
#   #   end
#   # end
# end



# -------------------------------------------------------------------------------------------------------------------------------------------------------------------


# class Contract < ApplicationRecord

#   has_many :invoices, dependent: :destroy

#   # Define allowed statuses
#   STATUSES = ["active", "pending", "completed", "cancelled"]


#   validates :title, :description, :client_name, :start_date, :end_date, :status, presence: true
#   validates :amount, presence: true, numericality: { greater_than: 0 }
#   validates :remaining_amount, numericality: { greater_than_or_equal_to: 0 }

#   before_create :set_remaining_amount


#   # Scope to get active contracts
#   scope :active, -> { where(status: "active") }

#   def self.ransackable_attributes(auth_object = nil)
#     ["amount", "created_at", "description", "id", "title", "updated_at", "client_name", "remaining_amount"]
#   end

#   # Method to check if contract is fully paid
#   def update_status_if_fully_paid
#     if self.status == "active" && total_paid_amount >= self.amount
#       self.update(status: "completed")
#     end
#   end

#   # Calculate total amount paid via invoices
#   def total_paid_amount
#     invoices.sum(:amount)
#   end
  
#   private

#   def set_remaining_amount
#     self.remaining_amount = amount
#   end

# end
