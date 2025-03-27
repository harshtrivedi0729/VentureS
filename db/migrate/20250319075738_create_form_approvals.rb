class CreateFormApprovals < ActiveRecord::Migration[8.0]
  def change
    create_table :form_approvals do |t|
      t.references :form, null: false, foreign_key: true
      t.integer :approved_by_id
      t.string :status

      t.timestamps
    end
  end
end
