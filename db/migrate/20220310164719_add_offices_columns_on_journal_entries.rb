# migration class for adding offices columns in journal entries
class AddOfficesColumnsOnJournalEntries < ActiveRecord::Migration[6.0]
  def change
    add_column :journal_entries, :branch_id, :string
    add_column :journal_entries, :branch_name, :string
    add_column :journal_entries, :area_id, :string
    add_column :journal_entries, :area_name, :string
    add_column :journal_entries, :regional_id, :string
    add_column :journal_entries, :regional_name, :string
  end
end
