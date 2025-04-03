class CreateQuestionAnswers < ActiveRecord::Migration[8.0]
  def change
    create_table :question_answers do |t|
      t.references :form_submit, null: false, foreign_key: true
      t.references :question, null: false, foreign_key: true
      t.text :answer_text
      t.jsonb :option_ids
      t.text :additional_remark

      t.timestamps
    end
  end
end

