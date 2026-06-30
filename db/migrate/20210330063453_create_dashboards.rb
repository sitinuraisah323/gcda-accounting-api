class CreateDashboards < ActiveRecord::Migration[6.0]
  def change
    create_table :dashboards do |t|
      t.string :office_id
      t.date :date
      t.string :month
      t.decimal :os_income
      t.timestamps
    end
  end
end
