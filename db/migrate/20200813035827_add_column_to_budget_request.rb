class AddColumnToBudgetRequest < ActiveRecord::Migration[6.0]
  def change
    add_column :budget_requests, :branch_office_id, :string
  end
end
