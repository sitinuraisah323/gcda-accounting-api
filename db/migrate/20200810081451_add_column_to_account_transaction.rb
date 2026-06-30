class AddColumnToAccountTransaction < ActiveRecord::Migration[6.0]
  def change
    add_column :account_transactions, :interest_rate, :float
    add_column :account_transactions, :office_cash, :integer
    add_column :account_transactions, :petty_cash, :integer
    add_column :account_transactions, :unforeseen_expenses, :integer
  end
end
