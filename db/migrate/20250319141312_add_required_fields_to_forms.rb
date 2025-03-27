class AddRequiredFieldsToForms < ActiveRecord::Migration[8.0]
  def change
    add_column :questions, :is_required, :boolean, default: false
    add_column :questions, :order, :integer, default: 0
  end
end
