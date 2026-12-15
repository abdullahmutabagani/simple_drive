class DatabaseStorage < StorageAdapter
  def store(id, data)
    StoredObject.create!(blob_id: id, data: data)
  end

  def retrieve(id)
    object = StoredObject.find_by!(blob_id: id)
    object.data
  end
end