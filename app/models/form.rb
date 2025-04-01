class Form < ApplicationRecord
  belongs_to :created_by, class_name: "User", foreign_key: :created_by_id
  belongs_to :contract
  
  has_many :questions, dependent: :destroy
  has_one :form_approval, dependent: :destroy
  has_many :form_submits, dependent: :destroy
  
  accepts_nested_attributes_for :questions, allow_destroy: true
  validates :title, presence: true
  validates :form_type, presence: true
  validates :contract_id, presence: true
  validates :status, presence: true, inclusion: { in: %w[pending approved rejected] }

  # Allow status updates
  def approve!
    update(status: 'approved')
  end

  def reject!
    update(status: 'rejected')
  end

end
