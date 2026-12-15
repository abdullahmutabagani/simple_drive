class CreateStoredObjects < ActiveRecord::Migration[8.1]
  def change
    create_table :stored_objects do |t|
      t.string :blob_id, null: false
      t.binary :data, null: false

      t.timestamps
    end

    add_index :stored_objects, :blob_id, unique: true
  end
end
