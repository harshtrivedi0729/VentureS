class RemoveOrderFromQuestions < ActiveRecord::Migration[8.0]
  def change
    remove_column :questions, :order, :integer
  end
end
