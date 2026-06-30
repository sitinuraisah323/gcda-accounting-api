class CreateAccountTransactions < ActiveRecord::Migration[6.0]
  def change
    create_table :account_transactions do |t|
      t.belongs_to :branch_office_account
      t.belongs_to :head_office_account
      t.boolean :transaction_type
      t.string :branch_office_id
      t.string :branch_office_name
      t.string :head_office_id
      t.string :head_office_name
      t.integer :amount
      t.text :description
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
