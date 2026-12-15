require "base64"
require "time"
require Rails.root.join("app/services/storage/storage_factory")

class V1::BlobsController < ApplicationController
  def create
    id = params[:id]
    encoded_data = params[:data]

    if id.blank? || encoded_data.nil?
      return render json: { error: "id and data are required" },
                    status: :bad_request
    end

    begin
      data = Base64.strict_decode64(encoded_data)
    rescue ArgumentError
      return render json: { error: "Invalid Base64 data" },
                    status: :bad_request
    end

    storage = StorageFactory.build

    begin
      Blob.transaction do
        blob = Blob.create!(
          id: id,
          storage_backend: ENV.fetch("STORAGE_BACKEND", "local"),
          size: data.bytesize
        )

        storage.store(id, data)

        render json: {
          id: blob.id,
          size: blob.size,
          created_at: blob.created_at.utc.iso8601
        }, status: :created
      end
    rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
      render json: { error: "Blob ID already exists" },
             status: :conflict
    rescue StandardError => e
      Rails.logger.error("Blob storage error: #{e.message}")
      render json: { error: "Could not store blob" },
             status: :internal_server_error
    end
  end

  def show
    blob = Blob.find_by(id: params[:id])

    unless blob
      return render json: { error: "Blob not found" },
                    status: :not_found
    end

    storage = StorageFactory.build(blob.storage_backend)
    data = storage.retrieve(blob.id)

    render json: {
      id: blob.id,
      data: Base64.strict_encode64(data),
      size: blob.size,
      created_at: blob.created_at.utc.iso8601
    }
  rescue ActiveRecord::RecordNotFound, Errno::ENOENT
    render json: { error: "Blob data not found" },
           status: :not_found
  rescue StandardError => e
    Rails.logger.error("Blob retrieval error: #{e.message}")
    render json: { error: "Could not retrieve blob" },
           status: :internal_server_error
  end
end
