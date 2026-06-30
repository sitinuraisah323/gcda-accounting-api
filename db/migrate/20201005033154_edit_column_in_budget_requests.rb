class EditColumnInBudgetRequests < ActiveRecord::Migration[6.0]
  def change
    remove_column :budget_requests, :nominal
    add_column :budget_requests, :nominal, :bigint
  end
end
