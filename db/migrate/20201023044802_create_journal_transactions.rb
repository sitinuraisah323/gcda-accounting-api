class CreateJournalTransactions < ActiveRecord::Migration[6.0]
  def change
    create_table :journal_transactions do |t|
      t.belongs_to :journal
      t.string :name
      t.text :detail
      t.integer :transaction_type
      t.date :publish_date
      t.boolean :status
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
