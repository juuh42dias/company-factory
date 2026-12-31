class CreateDepartments < ActiveRecord::Migration[8.1]
  def change
    create_table :departments do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.text :purpose, null: false
      t.string :erp_module, null: false
      t.string :macro_process, null: false, default: "meio"
      t.integer :autonomy_level, null: false, default: 1
      t.jsonb :kpis, null: false, default: []
      t.integer :position, null: false, default: 0
      t.text :charter, null: false, default: ""
      t.timestamps
    end
    add_index :departments, :code, unique: true
    add_index :departments, :macro_process
  end
end
