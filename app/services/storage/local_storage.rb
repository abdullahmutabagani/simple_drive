require "fileutils"
require "digest"

class LocalStorage < StorageAdapter
  def initialize(storage_path)
    @storage_path = storage_path
    FileUtils.mkdir_p(@storage_path)
  end

  def store(id, data)
    File.binwrite(path_for(id), data)
  end

  def retrieve(id)
    File.binread(path_for(id))
  end

  private

  def path_for(id)
    filename = Digest::SHA256.hexdigest(id)
    File.join(@storage_path, filename)
  end
end
