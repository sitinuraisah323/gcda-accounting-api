class UpdateWorkingCapitalsAddCapitalType < ActiveRecord::Migration[6.0]
  def change
    add_column :working_capitals, :capital_type, :integer, :default => 0
  end
end
