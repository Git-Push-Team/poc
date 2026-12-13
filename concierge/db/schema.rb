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

ActiveRecord::Schema[8.1].define(version: 2026_12_03_210000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "vector"

  create_table "sim_employees", force: :cascade do |t|
    t.string "external_id", null: false
    t.string "company", null: false
    t.string "email", null: false
    t.string "time_zone", default: "Europe/Rome", null: false
    t.boolean "auto_approve", default: false, null: false
    t.index ["company", "email"], name: "index_sim_employees_on_company_and_email", unique: true
    t.index ["external_id"], name: "index_sim_employees_on_external_id", unique: true
  end

  create_table "sim_leave_requests", force: :cascade do |t|
    t.string "external_id", null: false
    t.bigint "sim_employee_id", null: false
    t.string "record_type", null: false
    t.string "status", null: false
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.string "start_time"
    t.string "end_time"
    t.string "notes"
    t.string "reject_reason"
    t.string "origin", default: "employee", null: false
    t.string "status_on_create"
    t.string "idempotency_key"
    t.datetime "cancelled_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["external_id"], name: "index_sim_leave_requests_on_external_id", unique: true
    t.index ["idempotency_key"], name: "index_sim_leave_requests_on_idempotency_key"
    t.index ["sim_employee_id"], name: "index_sim_leave_requests_on_sim_employee_id"
  end

  add_foreign_key "sim_leave_requests", "sim_employees"
end
