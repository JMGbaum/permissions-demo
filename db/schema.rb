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

ActiveRecord::Schema[8.0].define(version: 2025_12_18_182714) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "role_assignments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "role_id", null: false
    t.string "assignee_type", null: false
    t.bigint "assignee_id", null: false
    t.index ["assignee_type", "assignee_id", "role_id"], name: "idx_on_assignee_type_assignee_id_role_id_a70dd34ebc", unique: true
    t.index ["assignee_type", "assignee_id"], name: "index_role_assignments_on_assignee"
    t.index ["role_id"], name: "index_role_assignments_on_role_id"
  end

  create_table "roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name", null: false
    t.integer "sort", default: 0, null: false
    t.bit_varying "permissions", limit: 64, default: "0", null: false
    t.bit_varying "negated_permissions", limit: 64, default: "0", null: false
    t.index ["name"], name: "index_roles_on_name", unique: true
    t.index ["sort"], name: "index_roles_on_sort"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name"
  end

  add_foreign_key "role_assignments", "roles", on_delete: :cascade
end
