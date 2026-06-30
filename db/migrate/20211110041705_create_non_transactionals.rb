class CreateNonTransactionals < ActiveRecord::Migration[6.0]
  def change
    create_table :non_transactionals do |t|
      t.string :name
      t.string :code
      t.text :description
      t.integer :transaction_type
      t.integer :cash_type
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
