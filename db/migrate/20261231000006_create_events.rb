class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.references :work_order, foreign_key: true
      t.references :department, foreign_key: true
      t.string :actor, null: false
      t.string :kind, null: false
      t.text :message, null: false
      t.jsonb :metadata, null: false, default: {}
      t.datetime :created_at, null: false
    end
    add_index :events, :created_at
  end
end
