class AddAttributeDetailNontransactionalToJournalEntries < ActiveRecord::Migration[6.0]
  def change
    add_column :journal_entries, :unit_description, :string, null: true
  end
end
