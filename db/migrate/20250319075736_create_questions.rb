class CreateQuestions < ActiveRecord::Migration[8.0]
  def change
    create_table :questions do |t|
      t.references :form, null: false, foreign_key: true
      t.references :question_type, null: false, foreign_key: true
      t.text :question_text
      t.boolean :is_remark

      t.timestamps
    end
  end
end
