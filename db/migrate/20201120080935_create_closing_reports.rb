class CreateClosingReports < ActiveRecord::Migration[6.0]
  def change
    create_table :closing_reports do |t|
      t.belongs_to :daily_cash
      t.datetime :closing_time
      t.integer :closing_balance
      t.string :cashier_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
