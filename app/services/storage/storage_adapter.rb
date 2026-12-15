class StorageAdapter
  def store(id, data)
    raise NotImplementedError, "Subclasses must implement store"
  end

  def retrieve(id)
    raise NotImplementedError, "Subclasses must implement retrieve"
  end
end