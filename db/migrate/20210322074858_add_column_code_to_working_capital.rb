class AddColumnCodeToWorkingCapital < ActiveRecord::Migration[6.0]
  def change
    add_column :working_capitals, :code, :string, limit: 50, after: 'id'
  end
end
