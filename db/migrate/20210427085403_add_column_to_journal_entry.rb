class AddColumnToJournalEntry < ActiveRecord::Migration[6.0]
  def change
    add_column :journal_entries, :daily_cash_id, :integer
  end
end
