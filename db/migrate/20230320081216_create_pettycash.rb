class CreatePettycash < ActiveRecord::Migration[6.0]
  def change
    create_table :petty_cashes do |t|
      t.belongs_to :daily_cash
      t.datetime :opening_time
      t.date :date_open
      t.integer :opening_balance
      t.integer :remaining_balance
      t.integer :closing_balance
      t.integer :cashier_id
      t.string :cashier_name
      t.string :office_id
      t.string :office_name
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
