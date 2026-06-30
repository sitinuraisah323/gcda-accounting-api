class CreateBranchOfficeAccounts < ActiveRecord::Migration[6.0]
  def change
    create_table :branch_office_accounts do |t|
      t.string :bank_code, null: false
      t.string :bank_name, null: false
      t.string :account_name, null: false
      t.string :account_number, null: false
      t.string :branch_office_id, null: false
      t.string :branch_office_name, null: false
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
