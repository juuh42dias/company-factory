class CreateHandoffs < ActiveRecord::Migration[8.1]
  def change
    create_table :handoffs do |t|
      t.references :work_order, null: false, foreign_key: true
      t.references :from_department, null: false, foreign_key: { to_table: :departments }
      t.references :to_department, null: false, foreign_key: { to_table: :departments }
      t.text :reason, null: false
      t.text :contract, null: false
      t.string :status, null: false, default: "proposto"
      t.datetime :accepted_at
      t.datetime :completed_at
      t.timestamps
    end
  end
end
