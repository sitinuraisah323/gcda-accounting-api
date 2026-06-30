class CreateAccountTransactionDetails < ActiveRecord::Migration[6.0]
  def change
    create_table :account_transaction_details do |t|
      t.belongs_to :account_transaction
      t.integer :office_cash
      t.integer :petty_cash
      t.integer :unforeseen_expenses
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
