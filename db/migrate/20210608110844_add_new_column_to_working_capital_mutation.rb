class AddNewColumnToWorkingCapitalMutation < ActiveRecord::Migration[6.0]
  def change
    add_column :working_capital_mutations, :transfer_method, :integer, default: 1
    add_column :working_capital_mutations, :sender_attachment, :string
    add_column :working_capital_mutations, :recipient_attachment, :string
    add_column :working_capital_mutations, :sender_office_code, :string
    add_column :working_capital_mutations, :status, :integer
    add_column :working_capital_mutations, :mutation_type, :integer
    remove_column :working_capital_mutations, :type, :integer
    add_belongs_to :working_capital_mutations, :working_capital
  end
end
