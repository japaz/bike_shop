class CreateOptionConstraints < ActiveRecord::Migration[7.0]
  def change
    create_table :option_constraints do |t|
      t.references :source_option, null: false, foreign_key: { to_table: :options }
      t.references :target_option, null: false, foreign_key: { to_table: :options }
      t.string :constraint_type, null: false # 'requires', 'excludes', etc.
      t.timestamps
    end
    add_index :option_constraints, [:source_option_id, :target_option_id],
              unique: true, name: 'index_option_constraints_on_source_and_target'
  end
end
