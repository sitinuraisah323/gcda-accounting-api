class ChangeColumnsOfDailyCashBalances < ActiveRecord::Migration[6.0]
  def change
    change_column :daily_cashes, :opening_balance, :decimal, precision: 15, scale: 3
    change_column :daily_cashes, :remaining_balance, :decimal, precision: 15, scale: 3
  end
end
