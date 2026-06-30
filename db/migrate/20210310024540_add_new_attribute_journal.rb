class AddNewAttributeJournal < ActiveRecord::Migration[6.0]
  def change
    add_column :journals, :office_id, :string
  end
end
