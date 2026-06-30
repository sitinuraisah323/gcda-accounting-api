class CreateReportCoas < ActiveRecord::Migration[6.0]
  def change
    create_table :report_coas do |t|
      t.string :name
      t.integer :coa_id
      t.integer :report_id

      t.timestamps
    end
  end
end
