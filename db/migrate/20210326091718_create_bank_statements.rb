class CreateBankStatements < ActiveRecord::Migration[6.0]
  def change
    create_table :bank_statements do |t|
      t.belongs_to :working_capital

      t.string :attachment
      t.string :description
      t.date :publish_date
      t.bigint :amount
      t.datetime :deleted_at, index: true

      t.timestamps
    end

    add_column :journals, :bank_statement_id, :integer
    add_column :closing_reports, :is_approve, :boolean
  end
end
