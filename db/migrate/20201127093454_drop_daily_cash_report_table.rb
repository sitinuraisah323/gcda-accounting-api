class DropDailyCashReportTable < ActiveRecord::Migration[6.0]
  def change
    drop_table :daily_cash_reports
  end
end
