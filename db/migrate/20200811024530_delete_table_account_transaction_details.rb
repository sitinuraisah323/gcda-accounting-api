class DeleteTableAccountTransactionDetails < ActiveRecord::Migration[6.0]
  def change
    drop_table(:account_transaction_details)
  end
end
