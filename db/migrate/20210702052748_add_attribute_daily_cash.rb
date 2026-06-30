class AddAttributeDailyCash < ActiveRecord::Migration[6.0]
  def change
    add_column :daily_cashes, :office_code, :string
  end
end
