class FormSubmit < ApplicationRecord
  belongs_to :form
  # belongs_to :sales, class_name: "User", foreign_key: 'sales_id'
  belongs_to :user
  belongs_to :contract
  has_many :question_answers, dependent: :destroy
  has_many :answers # Assuming answers are stored here
  has_many :questions, through: :form # This should only exist if Form has_many :questions

  accepts_nested_attributes_for :questions, allow_destroy: true

  validates :form, presence: true
  validates :user, presence: true
  validates :contract, presence: true
  
end