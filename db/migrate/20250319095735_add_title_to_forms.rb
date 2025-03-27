class AddTitleToForms < ActiveRecord::Migration[8.0]
  def change
    add_column :forms, :title, :string
  end
end
