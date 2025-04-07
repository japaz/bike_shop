# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_04_07_120632) do
  create_table "cart_item_selections", force: :cascade do |t|
    t.integer "cart_item_id", null: false
    t.integer "option_id", null: false
    t.decimal "price_at_selection", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cart_item_id", "option_id"], name: "index_cart_item_selections_on_cart_item_id_and_option_id", unique: true
    t.index ["cart_item_id"], name: "index_cart_item_selections_on_cart_item_id"
    t.index ["option_id"], name: "index_cart_item_selections_on_option_id"
  end

  create_table "cart_items", force: :cascade do |t|
    t.integer "cart_id", null: false
    t.integer "product_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cart_id"], name: "index_cart_items_on_cart_id"
    t.index ["product_id"], name: "index_cart_items_on_product_id"
  end

  create_table "carts", force: :cascade do |t|
    t.string "email"
    t.string "session_token"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_carts_on_email", unique: true
    t.index ["session_token"], name: "index_carts_on_session_token", unique: true
  end

  create_table "conditional_prices", force: :cascade do |t|
    t.integer "option_id", null: false
    t.integer "conditional_option_id", null: false
    t.decimal "override_price", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conditional_option_id"], name: "index_conditional_prices_on_conditional_option_id"
    t.index ["option_id", "conditional_option_id"], name: "index_conditional_prices_on_option_and_conditional", unique: true
    t.index ["option_id"], name: "index_conditional_prices_on_option_id"
  end

  create_table "option_constraints", force: :cascade do |t|
    t.integer "source_option_id", null: false
    t.integer "target_option_id", null: false
    t.string "constraint_type", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source_option_id", "target_option_id"], name: "index_option_constraints_on_source_and_target", unique: true
    t.index ["source_option_id"], name: "index_option_constraints_on_source_option_id"
    t.index ["target_option_id"], name: "index_option_constraints_on_target_option_id"
  end

  create_table "options", force: :cascade do |t|
    t.integer "part_id", null: false
    t.string "name", null: false
    t.decimal "base_price", precision: 10, scale: 2, null: false
    t.boolean "in_stock", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["part_id"], name: "index_options_on_part_id"
  end

  create_table "parts", force: :cascade do |t|
    t.integer "product_id", null: false
    t.string "name", null: false
    t.text "description"
    t.boolean "required", default: true
    t.integer "display_order"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_parts_on_product_id"
  end

  create_table "products", force: :cascade do |t|
    t.string "name", null: false
    t.text "description", null: false
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "cart_item_selections", "cart_items"
  add_foreign_key "cart_item_selections", "options"
  add_foreign_key "cart_items", "carts"
  add_foreign_key "cart_items", "products"
  add_foreign_key "conditional_prices", "options"
  add_foreign_key "conditional_prices", "options", column: "conditional_option_id"
  add_foreign_key "option_constraints", "options", column: "source_option_id"
  add_foreign_key "option_constraints", "options", column: "target_option_id"
  add_foreign_key "options", "parts"
  add_foreign_key "parts", "products"
end
