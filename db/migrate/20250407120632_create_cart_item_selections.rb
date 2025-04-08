class CreateCartItemSelections < ActiveRecord::Migration[7.0]
  def change
    create_table :cart_item_selections do |t|
      t.references :cart_item, null: false, foreign_key: true
      t.references :option, null: false, foreign_key: true
      t.timestamps
    end
    add_index :cart_item_selections, [:cart_item_id, :option_id], unique: true
  end
end
