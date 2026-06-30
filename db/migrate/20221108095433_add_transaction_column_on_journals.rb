class AddTransactionColumnOnJournals < ActiveRecord::Migration[6.0]
  def change
    add_column :journals, :transaction_id, :integer
    add_column :journals, :transaction_type, :string
  end
end
