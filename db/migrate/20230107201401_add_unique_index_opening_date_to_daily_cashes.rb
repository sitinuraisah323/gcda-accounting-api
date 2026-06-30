class AddUniqueIndexOpeningDateToDailyCashes < ActiveRecord::Migration[6.0]
  def change
    add_index :daily_cashes, [:date_open, :office_id, :deleted_at], unique: true
  end
end
