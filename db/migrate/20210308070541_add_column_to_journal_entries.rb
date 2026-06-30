class AddColumnToJournalEntries < ActiveRecord::Migration[6.0]
  def change
    add_column :journal_entries, :office_id, :string
  end
end
