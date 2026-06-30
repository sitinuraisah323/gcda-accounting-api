class AddAttributeOnJournalEntry < ActiveRecord::Migration[6.0]
  def change
    add_column :journal_entries, :is_cash_entry, :boolean, default: false, index: true
    add_column :journal_entries, :is_balance_affected, :boolean, default: false
  end
end
