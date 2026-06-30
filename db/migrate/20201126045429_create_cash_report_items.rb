class CreateCashReportItems < ActiveRecord::Migration[6.0]
  def change
    create_table :cash_report_items do |t|
      t.belongs_to :daily_cash
      t.belongs_to :closing_report
      t.integer :nominal
      t.integer :quantity
      t.integer :money_type
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
