class DropCoa < ActiveRecord::Migration[6.0]
  def change
    drop_table :coas
    drop_table :coa_accounts
    drop_table :report_coas
  end
end
