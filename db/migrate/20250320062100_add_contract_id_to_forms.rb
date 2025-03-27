class AddContractIdToForms < ActiveRecord::Migration[8.0]
  def change
    add_column :forms, :contract_id, :integer, null: true  # Allow NULL values initially
    add_foreign_key :forms, :contracts

    # Assign a default contract_id for existing records (Update this query as needed)
    default_contract = Contract.first&.id || 1  # Set to the first contract or use an existing ID
    Form.update_all(contract_id: default_contract)

    change_column_null :forms, :contract_id, false  # Now enforce NOT NULL
  end
end
