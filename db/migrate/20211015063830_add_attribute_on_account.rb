class AddAttributeOnAccount < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :is_cash_account, :boolean, default: false, index: true
  end
end
