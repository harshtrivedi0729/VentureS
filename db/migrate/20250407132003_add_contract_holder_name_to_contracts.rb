class AddContractHolderNameToContracts < ActiveRecord::Migration[8.0]
  def change
    add_column :contracts, :contract_holder_name, :string
  end
end
