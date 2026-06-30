class DropTable < ActiveRecord::Migration[6.0]
  def change
    drop_table :journal_transaction_details
    drop_table :journal_transactions
    remove_column :journals, :journal_number
    remove_column :journals, :status
    remove_column :journals, :transaction_id
  end
end
