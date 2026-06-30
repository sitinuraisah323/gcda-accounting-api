class CreateChartOfAccountAndCategory < ActiveRecord::Migration[6.0]
  def change
    create_table :categories do |t|
      t.string :name, unique: true, required: true
      t.string :number, unique: true, required: true
      t.text :description
      t.integer :parent_id, index: true
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true
      t.timestamps
      t.boolean :is_parent, index: true, default: false
      t.boolean :locked, index: true, default: false
    end

    add_column :accounts, :name, :string
    add_column :accounts, :number, :string
    add_belongs_to :accounts, :category
  end
end
