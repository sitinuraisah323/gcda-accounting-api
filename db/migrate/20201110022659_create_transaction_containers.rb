class CreateTransactionContainers < ActiveRecord::Migration[6.0]
  def change
    create_table :transaction_containers do |t|
      t.integer :transaction_id
      t.date :contract_date
      t.integer :rental_fee
      t.bigint :loan_amount
      t.string :sge
      t.integer :accrual_order
      t.belongs_to :journal

      t.timestamps
    end
  end
end
