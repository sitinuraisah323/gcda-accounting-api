class CreateJournalTypes < ActiveRecord::Migration[6.0]
  def change
    create_table :journal_types do |t|
      t.string :name
      t.string :description
      t.string :prefix
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
