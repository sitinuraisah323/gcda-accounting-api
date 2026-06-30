class ChangeColumnCashierIdPettyCash < ActiveRecord::Migration[6.0]
  def change
    remove_column :petty_cashes, :cashier_id, :int
    add_column :petty_cashes, :cashier_id, :string
  end
end
