class EditJournal < ActiveRecord::Migration[6.0]
  def change
    add_column :journals, :publish_date, :date
    add_column :journals, :journal_number, :string
    add_column :journals, :journal_type_id, :integer
    add_column :journals, :journal_type_name, :string
    add_column :journals, :transaction_id, :integer
    remove_column :journals, :query_type, :integer
  end
end
