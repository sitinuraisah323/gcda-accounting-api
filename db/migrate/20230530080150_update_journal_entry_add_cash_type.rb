class UpdateJournalEntryAddCashType < ActiveRecord::Migration[6.0]
  def change
    add_column :journal_entries, :cash_type, :integer, :default => 0
  end
end
