class CreateBudgetRequests < ActiveRecord::Migration[6.0]
  def change
    create_table :budget_requests do |t|
      t.belongs_to :budget_request_type
      t.string :number, null: false
      t.integer :nominal, null: false
      t.date :request_date, null: false
      t.text :description
      t.string :attachment
      t.string :branch_office_name, null: false
      t.string :requested_user, null: false
      t.integer :status, null: false, default: 0
      t.string :approved_by
      t.datetime :approved_at
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
