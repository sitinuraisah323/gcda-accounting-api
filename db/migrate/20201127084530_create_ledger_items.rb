class CreateLedgerItems < ActiveRecord::Migration[6.0]
  def change
    create_table :ledger_items do |t|
      t.belongs_to :daily_cash
      t.integer :after_balance
      t.integer :initial_balance
      t.integer :balance
      t.integer :balance_type
      t.string :ref
      t.string :description
      t.string :office_id, index: true
      t.string :office_name
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
