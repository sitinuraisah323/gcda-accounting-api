class AddNewColumnToDailyCash < ActiveRecord::Migration[6.0]
  def change
    add_column :daily_cashes, :cashier_status, :boolean, default: false
  end
end
