class AddAttributeToJournalEntry < ActiveRecord::Migration[6.0]
  def change
    add_column :journal_entries, :document_number, :string
  end
end
