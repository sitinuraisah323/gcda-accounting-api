# migration class for add office name to journal entries
class AddOfficeNameToJournalEntries < ActiveRecord::Migration[6.0]
  def change
    add_column :journal_entries, :office_name, :string
  end
end
