class CreateOptions < ActiveRecord::Migration[8.0]
  def change
    create_table :options do |t|
      t.references :part, null: false, foreign_key: true
      t.string :name, null: false
      t.decimal :base_price, precision: 10, scale: 2, null: false
      t.boolean :in_stock, default: true
      t.timestamps
    end
  end
end
