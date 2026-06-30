class CreateJournalTransactionDetails < ActiveRecord::Migration[6.0]
  def change
    create_table :journal_transaction_details do |t|
      t.belongs_to :journal_transaction
      t.belongs_to :coa
      t.string :name
      t.bigint :amount
      t.integer :transaction_type
      t.datetime :deleted_at, index: true

      t.timestamps
    end
    add_index :journal_transaction_details, :transaction_type
  end
end
