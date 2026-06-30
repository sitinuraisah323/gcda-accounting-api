class AddIndexToWorkingCapitalApprovals < ActiveRecord::Migration[6.0]
  def up
    add_index :working_capital_approvals, [:office_type, :working_capital_id, :deleted_at], unique: true, name: 'index_working_capital_approvals_office_uniq'
  end

  def down
    remove_index :working_capital_approvals, name: 'index_working_capital_approvals_office_uniq'
  end
end
