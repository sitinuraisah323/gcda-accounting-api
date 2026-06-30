class CreateWorkingCapitalMutations < ActiveRecord::Migration[6.0]
  def change
    create_table :working_capital_mutations do |t|
      t.belongs_to :working_capitals
      t.datetime :publish_date
      t.string :mutate_by_id
      t.string :mutate_by_name
      t.integer :type
      t.integer :amount
      t.string :sender_office_id
      t.string :receiving_office_id
      t.string :sender_office_name
      t.string :receiving_office_name
      t.datetime :deleted_at, index: true

      t.timestamps
    end

    add_column :journals, :working_capital_mutation_id, :integer
  end
end
