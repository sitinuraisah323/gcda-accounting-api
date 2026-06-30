class CreatePettyCashReport < ActiveRecord::Migration[6.0]
  def change
    create_table :petty_cash_reports do |t|
      t.belongs_to :petty_cash
      t.integer :type
      t.integer :nominal
      t.integer :quantity
      t.integer :money_type
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
