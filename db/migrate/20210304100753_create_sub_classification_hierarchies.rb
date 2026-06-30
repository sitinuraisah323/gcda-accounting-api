class CreateSubClassificationHierarchies < ActiveRecord::Migration[6.0]
  def change
    create_table :sub_classification_hierarchies, id: false do |t|
      t.integer :ancestor_id, null: false
      t.integer :descendant_id, null: false
      t.integer :generations, null: false
    end

    add_index :sub_classification_hierarchies, [:ancestor_id, :descendant_id, :generations],
              unique: true,
              name: 'sub_classification_anc_desc_idx'

    add_index :sub_classification_hierarchies, [:descendant_id],
              name: 'sub_classification_desc_idx'
  end
end
