class CreateWorkingCapitals < ActiveRecord::Migration[6.0]
  def change
    create_table :working_capitals do |t|
      t.string :requested_office_id
      t.string :requested_office_name
      t.integer :amount
      t.integer :status, default: 0
      t.string :office_allowed

      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
