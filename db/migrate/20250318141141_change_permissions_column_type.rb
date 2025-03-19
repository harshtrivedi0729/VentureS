class ChangePermissionsColumnType < ActiveRecord::Migration[8.0]
  def change
    remove_column :users, :permissions
    add_column :users, :permissions, :string, array: true, default: []
  end
end
