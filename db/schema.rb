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

ActiveRecord::Schema[8.1].define(version: 2026_12_31_000006) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "agents", force: :cascade do |t|
    t.bigint "department_id", null: false
    t.bigint "reports_to_id"
    t.string "key", null: false
    t.string "name", null: false
    t.text "mission", null: false
    t.jsonb "tools", default: [], null: false
    t.integer "autonomy_level", default: 1, null: false
    t.string "model_tier", default: "equilibrio", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["department_id"], name: "index_agents_on_department_id"
    t.index ["key"], name: "index_agents_on_key", unique: true
    t.index ["reports_to_id"], name: "index_agents_on_reports_to_id"
  end

  create_table "departments", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.text "purpose", null: false
    t.string "erp_module", null: false
    t.string "macro_process", default: "meio", null: false
    t.integer "autonomy_level", default: 1, null: false
    t.jsonb "kpis", default: [], null: false
    t.integer "position", default: 0, null: false
    t.text "charter", default: "", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_departments_on_code", unique: true
    t.index ["macro_process"], name: "index_departments_on_macro_process"
  end

  create_table "events", force: :cascade do |t|
    t.bigint "work_order_id"
    t.bigint "department_id"
    t.string "actor", null: false
    t.string "kind", null: false
    t.text "message", null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.index ["created_at"], name: "index_events_on_created_at"
    t.index ["department_id"], name: "index_events_on_department_id"
    t.index ["work_order_id"], name: "index_events_on_work_order_id"
  end

  create_table "handoffs", force: :cascade do |t|
    t.bigint "work_order_id", null: false
    t.bigint "from_department_id", null: false
    t.bigint "to_department_id", null: false
    t.text "reason", null: false
    t.text "contract", null: false
    t.string "status", default: "proposto", null: false
    t.datetime "accepted_at"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["from_department_id"], name: "index_handoffs_on_from_department_id"
    t.index ["to_department_id"], name: "index_handoffs_on_to_department_id"
    t.index ["work_order_id"], name: "index_handoffs_on_work_order_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.string "name", null: false
    t.string "legal_name"
    t.text "mission"
    t.string "timezone", default: "America/Sao_Paulo", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "work_orders", force: :cascade do |t|
    t.string "code", null: false
    t.string "title", null: false
    t.text "description", null: false
    t.string "requester", default: "Diretoria", null: false
    t.bigint "department_id", null: false
    t.bigint "assigned_agent_id"
    t.string "status", default: "aberta", null: false
    t.string "priority", default: "normal", null: false
    t.date "due_on"
    t.text "acceptance_criteria"
    t.text "evidence"
    t.string "gate"
    t.string "approval_name"
    t.text "approval_note"
    t.string "source", default: "manual", null: false
    t.text "triage_rationale"
    t.datetime "opened_at"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["assigned_agent_id"], name: "index_work_orders_on_assigned_agent_id"
    t.index ["code"], name: "index_work_orders_on_code", unique: true
    t.index ["department_id"], name: "index_work_orders_on_department_id"
    t.index ["status"], name: "index_work_orders_on_status"
  end

  add_foreign_key "agents", "agents", column: "reports_to_id"
  add_foreign_key "agents", "departments"
  add_foreign_key "events", "departments"
  add_foreign_key "events", "work_orders"
  add_foreign_key "handoffs", "departments", column: "from_department_id"
  add_foreign_key "handoffs", "departments", column: "to_department_id"
  add_foreign_key "handoffs", "work_orders"
  add_foreign_key "work_orders", "agents", column: "assigned_agent_id"
  add_foreign_key "work_orders", "departments"
end
