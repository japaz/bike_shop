class CreateConditionalPrices < ActiveRecord::Migration[7.0]
  def change
    create_table :conditional_prices do |t|
      t.references :option, null: false, foreign_key: true
      t.references :conditional_option, null: false, foreign_key: { to_table: :options }
      t.decimal :override_price, precision: 10, scale: 2, null: false
      t.timestamps
    end
    add_index :conditional_prices, [:option_id, :conditional_option_id],
              unique: true, name: 'index_conditional_prices_on_option_and_conditional'
  end
end
