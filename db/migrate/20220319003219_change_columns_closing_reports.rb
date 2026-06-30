class ChangeColumnsClosingReports < ActiveRecord::Migration[6.0]
  def change
    change_column :closing_reports, :closing_balance, :decimal, precision: 15, scale: 3
  end
end
