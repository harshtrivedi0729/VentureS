class RemoveAdditionalRemarkFromQuestionAnswers < ActiveRecord::Migration[8.0]
  def change
    remove_column :question_answers, :additional_remark, :text
  end
end
