class AddUserIdToFormSubmits < ActiveRecord::Migration[8.0]
  def change
    add_reference :form_submits, :user, null: false, foreign_key: true
  end
end
