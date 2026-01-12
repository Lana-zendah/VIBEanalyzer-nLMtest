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

ActiveRecord::Schema[8.1].define(version: 2024_12_21_010000) do
  create_table "datasets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "firebase_url", null: false
    t.string "gemini_file_uri"
    t.datetime "gemini_upload_timestamp"
    t.integer "project_id", null: false
    t.integer "size_mb"
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_datasets_on_project_id"
  end

  create_table "messages", force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.boolean "is_report_trigger", default: false
    t.string "model_used"
    t.integer "project_id", null: false
    t.string "role", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_messages_on_project_id"
  end

  create_table "projects", force: :cascade do |t|
    t.string "active_dataset_id"
    t.datetime "created_at", null: false
    t.datetime "last_updated_at"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.string "user_id", null: false
    t.index ["user_id", "name"], name: "index_projects_on_user_id_and_name", unique: true
  end

  create_table "reports", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.integer "project_id", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_reports_on_project_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "firebase_uid", null: false
    t.string "profile_image_url"
    t.datetime "updated_at", null: false
    t.string "username"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["firebase_uid"], name: "index_users_on_firebase_uid", unique: true
  end

  add_foreign_key "datasets", "projects", on_delete: :cascade
  add_foreign_key "messages", "projects", on_delete: :cascade
  add_foreign_key "reports", "projects"
end
