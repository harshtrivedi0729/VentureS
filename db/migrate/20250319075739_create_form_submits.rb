class CreateFormSubmits < ActiveRecord::Migration[8.0]
  def change
    create_table :form_submits do |t|
      t.references :form, null: false, foreign_key: true
      t.integer :contract_id
      t.integer :sales_id

      t.timestamps
    end
  end
end
