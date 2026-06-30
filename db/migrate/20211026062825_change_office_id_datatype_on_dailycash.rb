class ChangeOfficeIdDatatypeOnDailycash < ActiveRecord::Migration[6.0]
  def change
    remove_column :daily_cashes, :cashier_id, :int
    add_column :daily_cashes, :cashier_id, :string
  end
end
