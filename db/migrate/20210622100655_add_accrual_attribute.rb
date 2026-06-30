class AddAccrualAttribute < ActiveRecord::Migration[6.0]
  def change
    add_column :transaction_containers, :office_id, :string
  end
end
