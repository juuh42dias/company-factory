class CreateOrganizations < ActiveRecord::Migration[8.1]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.string :legal_name
      t.text :mission
      t.string :timezone, null: false, default: "America/Sao_Paulo"
      t.timestamps
    end
  end
end
