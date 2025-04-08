class RemoveformIdFromquestionAnswers < ActiveRecord::Migration[8.0]
  def change
    remove_column :question_answers, :form_id, :bigint
  end
end
