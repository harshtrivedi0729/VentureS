class FormApproval < ApplicationRecord
  belongs_to :form
  belongs_to :approved_by, class_name: "User", foreign_key: 'approved_by_id'

  validates :status, inclusion: { in: %w[approved rejected] }
end

