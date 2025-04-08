class RemoveContractHolderNameFromContract < ActiveRecord::Migration[8.0]
  def change
    remove_column :contracts, :contract_holder_name, :string
  end
end
