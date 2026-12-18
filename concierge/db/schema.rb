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

ActiveRecord::Schema[8.1].define(version: 2026_12_17_120000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "vector"

  create_table "companies", force: :cascade do |t|
    t.string "name", null: false
    t.string "nexum_credential_ref", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "interactions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "company_id", null: false
    t.string "tool", null: false
    t.string "outcome", null: false
    t.string "error_code"
    t.string "nexum_request_id"
    t.integer "latency_ms", null: false
    t.datetime "created_at", null: false
    t.index ["company_id"], name: "index_interactions_on_company_id"
    t.index ["user_id"], name: "index_interactions_on_user_id"
  end

  create_table "portions", force: :cascade do |t|
    t.bigint "source_version_id", null: false
    t.integer "position", null: false
    t.integer "page", null: false
    t.string "title"
    t.text "text", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source_version_id"], name: "index_portions_on_source_version_id"
  end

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
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "origin", default: "employee", null: false
    t.string "status_on_create"
    t.string "idempotency_key"
    t.datetime "cancelled_at"
    t.index ["external_id"], name: "index_sim_leave_requests_on_external_id", unique: true
    t.index ["idempotency_key"], name: "index_sim_leave_requests_on_idempotency_key"
    t.index ["sim_employee_id"], name: "index_sim_leave_requests_on_sim_employee_id"
  end

  create_table "source_versions", force: :cascade do |t|
    t.bigint "source_id", null: false
    t.string "label", null: false
    t.string "state", default: "pending", null: false
    t.string "failure_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source_id"], name: "index_source_versions_on_source_id"
    t.index ["source_id"], name: "index_source_versions_one_active", unique: true, where: "((state)::text = 'active'::text)"
    t.check_constraint "state::text = ANY (ARRAY['pending'::character varying, 'processing'::character varying, 'active'::character varying, 'failed'::character varying, 'retired'::character varying]::text[])", name: "source_versions_state"
  end

  create_table "sources", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "title", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_sources_on_company_id"
  end

  create_table "users", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "email", null: false
    t.string "nexum_email", null: false
    t.string "nexum_id"
    t.string "nexum_time_zone"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_users_on_company_id"
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "interactions", "companies"
  add_foreign_key "interactions", "users"
  add_foreign_key "portions", "source_versions"
  add_foreign_key "sim_leave_requests", "sim_employees"
  add_foreign_key "source_versions", "sources"
  add_foreign_key "sources", "companies"
  add_foreign_key "users", "companies"
end
