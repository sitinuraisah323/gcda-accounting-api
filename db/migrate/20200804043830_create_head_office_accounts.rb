class CreateHeadOfficeAccounts < ActiveRecord::Migration[6.0]
  def change
    create_table :head_office_accounts do |t|
      t.string :bank_code
      t.string :bank_name
      t.string :account_name
      t.string :account_number
      t.string :head_office_id
      t.string :head_office_name
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
