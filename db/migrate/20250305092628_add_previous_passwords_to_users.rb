class AddPreviousPasswordsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :previous_passwords, :text
  end
end
