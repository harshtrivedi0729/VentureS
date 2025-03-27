class Question < ApplicationRecord
  belongs_to :form
  belongs_to :question_type
  # has_many :question_options, dependent: :destroy
  # before_save :set_question_type_id
  has_many :options, dependent: :destroy
  has_many :question_answers, dependent: :destroy

  # accepts_nested_attributes_for :question_options, allow_destroy: true
  accepts_nested_attributes_for :options, allow_destroy: true

  validates :question_text, presence: true
  validates :question_type, presence: true
  # validates :question_type_id, presence: true # Fixes incorrect validation
  # validates :question_type, presence: true
  # Define the allowed question types
  # QUESTION_TYPES = [ "Text", "Multiple Choice", "Rating", "Selection", "Checkbox", "Radio Button" ].freeze

  # QUESTION_TYPE_IDS = {
  #   "text" => 1,
  #   "multiple_choice" => 2,
  #   "rating" => 3,
  #   "selection" => 4,
  #   "checkbox" => 5,
  #   "radio" => 6
  # }.freeze

  # private

  # def set_question_type_id
  #   self.question_type_id = QUESTION_TYPE_IDS[question_type] || nil
  # end
end


