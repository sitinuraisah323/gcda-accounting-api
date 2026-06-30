class CreateNonTransactionalItems < ActiveRecord::Migration[6.0]
  def change
    create_table :non_transactional_items do |t|
      t.belongs_to :non_transactional
      t.belongs_to :account
      t.string :region_id
      t.string :region_name
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true
      t.timestamps
    end
  end
end
