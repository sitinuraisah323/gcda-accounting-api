class ChangWorkingCapital < ActiveRecord::Migration[6.0]
  def change
    add_column :working_capital_approvals, :deleted_at, :datetime, index: true
    remove_column :working_capitals, :office_allowed, :string
    add_column :working_capitals, :office_allowed, :text, array: true
    add_index :working_capital_approvals, :deleted_at
    add_column :working_capital_approvals, :office_name, :string
  end
end
