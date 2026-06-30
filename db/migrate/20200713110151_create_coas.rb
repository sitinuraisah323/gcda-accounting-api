class CreateCoas < ActiveRecord::Migration[6.0]
  def change
    create_table :coas do |t|
      t.string :name
      t.integer :parent_id
      t.integer :level
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
