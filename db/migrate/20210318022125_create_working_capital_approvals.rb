class CreateWorkingCapitalApprovals < ActiveRecord::Migration[6.0]
  def change
    create_table :working_capital_approvals do |t|
      t.belongs_to :working_capital
      t.string :office_id
      t.integer :office_type
      t.integer :approval_status
      t.string :rejected_reason

      t.timestamps
    end
  end
end
