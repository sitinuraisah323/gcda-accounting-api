class AddColumnAttachmentToWorkingCapital < ActiveRecord::Migration[6.0]
  def change
    add_column :working_capitals, :attachment, :string, limit: 255
  end
end
