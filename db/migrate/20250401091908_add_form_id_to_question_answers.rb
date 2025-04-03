class AddFormIdToQuestionAnswers < ActiveRecord::Migration[8.0]
  def change
    add_reference :question_answers, :form, null: true, foreign_key: true 
  end
end
