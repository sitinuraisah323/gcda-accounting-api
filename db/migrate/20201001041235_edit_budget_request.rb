class EditBudgetRequest < ActiveRecord::Migration[6.0]
  def change
    remove_column :budget_requests, :number
    remove_column :budget_requests, :request_date
    remove_column :budget_requests, :requested_user
    remove_column :budget_requests, :approved_by
    add_column :budget_requests, :request_date, :datetime
    add_column :budget_requests, :requested_user_id, :string
    add_column :budget_requests, :requested_user_name, :string
    add_column :budget_requests, :approved_by_user_name, :string
    add_column :budget_requests, :approved_by_user_id, :string
    add_column :budget_requests, :code, :string
  end
end
