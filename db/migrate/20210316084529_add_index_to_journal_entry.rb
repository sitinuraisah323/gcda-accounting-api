class AddIndexToJournalEntry < ActiveRecord::Migration[6.0]
  def change
    add_index :journal_entries, :office_id
    add_index :journal_entries, :transaction_type
  end
end
