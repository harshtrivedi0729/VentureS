class QuestionAnswer < ApplicationRecord
  belongs_to :form_submit
  belongs_to :question
  belongs_to :option, optional: true # For radio/selection
  has_many :options, foreign_key: :id, class_name: "Option" # For checkboxes

  validates :form_submit, presence: true
  validates :question, presence: true
end