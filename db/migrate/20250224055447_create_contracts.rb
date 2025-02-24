class CreateContracts < ActiveRecord::Migration[8.0]
  def change
    create_table :contracts do |t|
      t.string :title
      t.text :description
      t.decimal :amount

      t.timestamps
    end
  end
end
