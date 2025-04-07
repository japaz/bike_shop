class CreateParts < ActiveRecord::Migration[7.0]
  def change
    create_table :parts do |t|
      t.references :product, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.boolean :required, default: true
      t.integer :display_order
      t.timestamps
    end
  end
end
