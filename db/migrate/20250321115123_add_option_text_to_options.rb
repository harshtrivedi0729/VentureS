class AddOptionTextToOptions < ActiveRecord::Migration[8.0]
  def change
    add_column :options, :option_text, :string
  end
end
