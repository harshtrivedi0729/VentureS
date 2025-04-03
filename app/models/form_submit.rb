class FormSubmit < ApplicationRecord
  belongs_to :form
  belongs_to :user
  belongs_to :contract
  has_many :question_answers, dependent: :destroy
  has_many :answers 
  has_many :questions, through: :form 
  

  accepts_nested_attributes_for :questions, allow_destroy: true

  validates :form, presence: true
  validates :user, presence: true
  validates :contract, presence: true

end