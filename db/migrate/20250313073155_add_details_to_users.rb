class AddDetailsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :phone, :string
    add_column :users, :company_name, :string
    add_column :users, :address, :text
    add_column :users, :city, :string
  end
end
