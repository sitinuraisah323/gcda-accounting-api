class AddNewColumnToBudgetRequest < ActiveRecord::Migration[6.0]
  def change
    add_column :budget_requests, :rejection_reason, :text
    add_column :budget_requests, :rejected_by_id, :integer
    add_column :budget_requests, :rejected_by_name, :string
  end
end
