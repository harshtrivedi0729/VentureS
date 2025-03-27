class QuestionAnswer < ApplicationRecord
  belongs_to :form_submit
  belongs_to :question
  belongs_to :form
  belongs_to :user


  validates :answer_text, presence: true, if: -> { option_ids.blank? }
end

