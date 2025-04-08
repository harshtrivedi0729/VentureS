class AddUserIdToContracts < ActiveRecord::Migration[8.0]
  def change
    add_reference :contracts, :user, foreign_key: true
  end
end
