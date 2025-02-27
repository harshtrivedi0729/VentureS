class ChangeStatusColumnTypeInInvoices < ActiveRecord::Migration[8.0]
  def change
    remove_column :invoices, :status, :string
    add_column :invoices, :status, :integer, default: 0, null: false
  end
end
