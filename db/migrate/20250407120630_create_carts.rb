class CreateCarts < ActiveRecord::Migration[7.0]
  def change
    create_table :carts do |t|
      t.string :email
      t.string :session_token
      t.timestamps
    end
    add_index :carts, :email, unique: true
    add_index :carts, :session_token, unique: true
  end
end
