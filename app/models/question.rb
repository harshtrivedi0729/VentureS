class Question < ApplicationRecord
  belongs_to :form
  belongs_to :question_type

  has_many :options, dependent: :destroy
  has_many :question_answers, dependent: :destroy

  accepts_nested_attributes_for :options, allow_destroy: true

  validates :question_text, presence: true
  validates :question_type, presence: true
end


