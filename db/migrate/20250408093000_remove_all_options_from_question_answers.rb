class RemoveAllOptionsFromQuestionAnswers < ActiveRecord::Migration[8.0]
  def change
    remove_column :question_answers, :all_options, :bigint
  end
end
