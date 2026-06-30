class AddAttributeToAccount < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :regional_id, :string
    add_column :accounts, :code, :string
  end
end
