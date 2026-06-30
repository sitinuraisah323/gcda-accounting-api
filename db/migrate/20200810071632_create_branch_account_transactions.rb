class CreateBranchAccountTransactions < ActiveRecord::Migration[6.0]
  def change
    create_table :branch_account_transactions do |t|
      t.integer :branch_sender_id, null: false
      t.integer :branch_receiver_id, null: false
      t.integer :branch_account_sender_id, null: false
      t.integer :branch_account_receiver_id, null: false
      t.string :branch_sender_name
      t.string :branch_receiver_name
      t.boolean :transaction_type
      t.integer :amount
      t.text :description
      t.integer :office_cash
      t.integer :petty_cash
      t.integer :unforeseen_expenses
      t.float :interest_rate
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
