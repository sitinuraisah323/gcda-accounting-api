class CreateCoaAccounts < ActiveRecord::Migration[6.0]
  def change
    create_table :coa_accounts do |t|
      t.integer :coa_id
      t.integer :account_id

      t.timestamps
    end
  end
end
