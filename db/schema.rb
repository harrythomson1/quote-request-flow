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

ActiveRecord::Schema[8.1].define(version: 2026_06_02_143704) do
  create_table "materials", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "unit", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_materials_on_name", unique: true
  end

  create_table "quote_requests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "customer_email", null: false
    t.string "customer_name", null: false
    t.string "delivery_postcode", null: false
    t.integer "material_id"
    t.text "notes"
    t.string "other_material_name"
    t.string "other_material_unit"
    t.integer "quantity", null: false
    t.datetime "updated_at", null: false
    t.index ["material_id"], name: "index_quote_requests_on_material_id"
  end

  create_table "quotes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "lead_time_days", null: false
    t.string "other_supplier_name"
    t.integer "price_pence", null: false
    t.integer "quote_request_id", null: false
    t.integer "supplier_id"
    t.datetime "updated_at", null: false
    t.index ["quote_request_id", "supplier_id"], name: "index_quotes_on_quote_request_id_and_supplier_id", unique: true
    t.index ["quote_request_id"], name: "index_quotes_on_quote_request_id"
    t.index ["supplier_id"], name: "index_quotes_on_supplier_id"
  end

  create_table "suppliers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_suppliers_on_name", unique: true
  end

  add_foreign_key "quote_requests", "materials"
  add_foreign_key "quotes", "quote_requests"
  add_foreign_key "quotes", "suppliers"
end
