class RemoveSalesIdFromFormSubmit < ActiveRecord::Migration[8.0]
  def change
    remove_column :form_submits, :sales_id, :integer
  end
end
