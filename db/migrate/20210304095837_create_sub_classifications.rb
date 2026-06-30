class CreateSubClassifications < ActiveRecord::Migration[6.0]
  def change
    create_table :sub_classifications do |t|
      t.string :name
      t.belongs_to :classification
      t.integer :account_prefix_count, default: 0
      t.string :prefix
      t.integer :prefix_count, default: 1
      t.integer :parent_id
      t.boolean :locked, default: false
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
