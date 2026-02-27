class CreateDartsCoreTables < ActiveRecord::Migration[8.1]
  def change
    create_table :players do |t|
      t.string :name, null: false
      t.boolean :active, null: false, default: true

      t.timestamps
    end
    add_index :players, :name, unique: true

    create_table :matches do |t|
      t.date :played_on, null: false, default: -> { "CURRENT_DATE" }

      t.timestamps
    end

    create_table :match_results do |t|
      t.references :match, null: false, foreign_key: true
      t.references :player, null: false, foreign_key: true
      t.integer :position, null: false
      t.integer :points, null: false

      t.timestamps
    end

    add_index :match_results, [ :match_id, :player_id ], unique: true
    add_index :match_results, [ :match_id, :position ], unique: true

    add_check_constraint :match_results, "position >= 1", name: "match_results_position_gte_1"
    add_check_constraint :match_results, "points >= 0", name: "match_results_points_gte_0"
  end
end
