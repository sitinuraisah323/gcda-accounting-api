class CreateApprovalRules < ActiveRecord::Migration[6.0]
  def change
    create_table :approval_rules do |t|
      t.integer :user_id, index: true
      t.string :user_name, null: false
      t.string :branch_office_id, index: true
      t.string :branch_office_name, null: false
      t.integer :role
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
