class CreateDailyCashReports < ActiveRecord::Migration[6.0]
  def change
    create_table :daily_cash_reports do |t|
      t.belongs_to :daily_cash
      t.integer :initial_balance
      t.integer :after_balance
      t.integer :balance
      t.integer :balance_type
      t.string :reff
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
