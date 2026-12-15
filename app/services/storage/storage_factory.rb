require Rails.root.join("app/services/storage/storage_adapter")
require Rails.root.join("app/services/storage/local_storage")
require Rails.root.join("app/services/storage/database_storage")
require Rails.root.join("app/services/storage/s3_storage")

class StorageFactory
  def self.build(backend = ENV.fetch("STORAGE_BACKEND", "local"))
    case backend
    when "local"
      storage_path = ENV.fetch(
        "LOCAL_STORAGE_PATH",
        Rails.root.join("storage/blobs").to_s
      )
      LocalStorage.new(storage_path)
    when "database"
      DatabaseStorage.new
    when "s3"
      S3Storage.new
    else
      raise "Invalid storage backend"
    end
  end
end