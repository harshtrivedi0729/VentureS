class AddRemainingAmountToContracts < ActiveRecord::Migration[8.0]
  def change
    add_column :contracts, :remaining_amount, :decimal, precision: 10, scale: 2, default: 0
  end
end
