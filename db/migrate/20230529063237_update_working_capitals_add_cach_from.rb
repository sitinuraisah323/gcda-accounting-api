class UpdateWorkingCapitalsAddCachFrom < ActiveRecord::Migration[6.0]
  def change
    add_column :working_capitals, :cash_from, :integer, :default => 0
  end
end
