class CreateAgents < ActiveRecord::Migration[8.1]
  def change
    create_table :agents do |t|
      t.references :department, null: false, foreign_key: true
      t.references :reports_to, foreign_key: { to_table: :agents }
      t.string :key, null: false
      t.string :name, null: false
      t.text :mission, null: false
      t.jsonb :tools, null: false, default: []
      t.integer :autonomy_level, null: false, default: 1
      t.string :model_tier, null: false, default: "equilibrio"
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :agents, :key, unique: true
  end
end
