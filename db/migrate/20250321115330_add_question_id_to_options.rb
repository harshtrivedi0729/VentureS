class AddQuestionIdToOptions < ActiveRecord::Migration[8.0]
  def change
    add_column :options, :question_id, :integer
  end
end
