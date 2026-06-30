class EditColumnInAccount < ActiveRecord::Migration[6.0]
  def change
    add_reference :accounts, :sub_classification
    add_column :accounts, :locked, :boolean, default: false
  end
end
