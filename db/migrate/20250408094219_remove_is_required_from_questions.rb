class RemoveIsRequiredFromQuestions < ActiveRecord::Migration[8.0]
  def change
    remove_column :questions, :is_required, :boolean
  end
end
