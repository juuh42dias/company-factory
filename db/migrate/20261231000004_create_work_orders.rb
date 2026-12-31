class CreateWorkOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :work_orders do |t|
      t.string :code, null: false
      t.string :title, null: false
      t.text :description, null: false
      t.string :requester, null: false, default: "Diretoria"
      t.references :department, null: false, foreign_key: true
      t.references :assigned_agent, foreign_key: { to_table: :agents }
      t.string :status, null: false, default: "aberta"
      t.string :priority, null: false, default: "normal"
      t.date :due_on
      t.text :acceptance_criteria
      t.text :evidence
      t.string :gate
      t.string :approval_name
      t.text :approval_note
      t.string :source, null: false, default: "manual"
      t.text :triage_rationale
      t.datetime :opened_at
      t.datetime :completed_at
      t.timestamps
    end
    add_index :work_orders, :code, unique: true
    add_index :work_orders, :status
  end
end
