class QuestionType < ApplicationRecord
  # The table holds:
  #   1 => Text
  #   2 => Multiple Choice
  #   3 => Rating
  #   4 => Selection
  #   5 => Checkbox
  #   6 => Radio Button
  has_many :questions
end



# class QuestionType < ApplicationRecord
#   has_many :questions
# end
