class ChangeStatusTypeInInvoices < ActiveRecord::Migration[8.0]
  def change
  end

  def up
    change_column :invoices, :status, 'integer USING CASE status 
      WHEN \'pending\' THEN 0 
      WHEN \'completed\' THEN 1 
      WHEN \'overdue\' THEN 2 
      ELSE 0 END', default: 0, null: false
  end

  def down
    change_column :invoices, :status, :string, default: "pending"
  end

end
