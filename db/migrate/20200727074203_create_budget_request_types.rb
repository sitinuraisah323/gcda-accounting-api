class CreateBudgetRequestTypes < ActiveRecord::Migration[6.0]
  def change
    create_table :budget_request_types do |t|
      t.belongs_to :coa
      t.string :name
      t.text :description
      t.boolean :status, default: true
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
