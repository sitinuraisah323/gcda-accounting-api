class UpdateNonTransactionalTransactionAddCashType < ActiveRecord::Migration[6.0]
  def change
    add_column :non_transactional_transactions, :cash_type, :integer, :default => 0
  end
end
