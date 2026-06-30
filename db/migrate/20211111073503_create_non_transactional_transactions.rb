class CreateNonTransactionalTransactions < ActiveRecord::Migration[6.0]
  def change
    create_table :non_transactional_transactions do |t|
      t.string :description
      t.string :document_number
      t.belongs_to :non_transactional
      t.string :number
      t.bigint :amount
      t.string :office_id
      t.string :office_name
      t.string :branch_id
      t.string :area_id
      t.string :region_id
      t.datetime :publish_time
      t.integer :status
      t.string :attachment
      t.string :created_by_id
      t.string :updated_by_id
      t.string :deleted_by_id
      t.datetime :deleted_at, index: true
      t.timestamps
    end
  end
end
