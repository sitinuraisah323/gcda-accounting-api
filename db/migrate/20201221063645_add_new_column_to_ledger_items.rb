class AddNewColumnToLedgerItems < ActiveRecord::Migration[6.0]
  def change
    add_reference :ledger_items, :account, index: true
  end
end
