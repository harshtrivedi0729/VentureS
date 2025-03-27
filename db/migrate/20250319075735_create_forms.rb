class CreateForms < ActiveRecord::Migration[8.0]
  def change
    create_table :forms do |t|
      t.integer :created_by_id
      t.string :status
      t.string :form_type

      t.timestamps
    end
  end
end
