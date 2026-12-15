class StoredObject < ApplicationRecord
  validates :blob_id, presence: true, uniqueness: true
end