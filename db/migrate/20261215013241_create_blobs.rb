class CreateBlobs < ActiveRecord::Migration[8.1]
  def change
    create_table :blobs, id: false do |t|
      t.string :id, primary_key: true
      t.string :storage_backend, null: false
      t.bigint :size, null: false

      t.timestamps
    end
  end
end
