class CreateJournalEntries < ActiveRecord::Migration[6.0]
  def change
    create_table :journal_entries do |t|
      t.belongs_to :journal
      t.belongs_to :account
      t.string :ref_code
      t.text :description
      t.integer :transaction_type
      t.bigint :amount
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
