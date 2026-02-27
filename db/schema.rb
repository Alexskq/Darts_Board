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

ActiveRecord::Schema[8.1].define(version: 2026_02_25_160852) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "match_results", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "match_id", null: false
    t.bigint "player_id", null: false
    t.integer "points", null: false
    t.integer "position", null: false
    t.datetime "updated_at", null: false
    t.index ["match_id", "player_id"], name: "index_match_results_on_match_id_and_player_id", unique: true
    t.index ["match_id", "position"], name: "index_match_results_on_match_id_and_position", unique: true
    t.index ["match_id"], name: "index_match_results_on_match_id"
    t.index ["player_id"], name: "index_match_results_on_player_id"
    t.check_constraint "\"position\" >= 1", name: "match_results_position_gte_1"
    t.check_constraint "points >= 0", name: "match_results_points_gte_0"
  end

  create_table "matches", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "played_on", default: -> { "CURRENT_DATE" }, null: false
    t.datetime "updated_at", null: false
  end

  create_table "players", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_players_on_name", unique: true
  end

  add_foreign_key "match_results", "matches"
  add_foreign_key "match_results", "players"
end
