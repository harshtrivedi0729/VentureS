class AddConstraintsToInvoices < ActiveRecord::Migration[8.0]
  def change
     # Ensure all existing invoices have a due_date before enforcing NOT NULL
     Invoice.where(due_date: nil).update_all(due_date: Date.today) # Use a reasonable fallback date

     change_column_null :invoices, :due_date, false # Now enforce NOT NULL
  end
end
