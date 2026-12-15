require "test_helper"

class BlobsControllerTest < ActionDispatch::IntegrationTest
  setup do
    ENV["API_BEARER_TOKEN"] = "test-token"
    ENV["STORAGE_BACKEND"] ||= "local"

    @headers = {
      "Authorization" => "Bearer test-token",
      "Content-Type" => "application/json"
    }
  end

  test "rejects requests without authentication" do
    get "/v1/blobs/test_id"

    assert_response :unauthorized
  end

  test "creates and retrieves a blob" do
    payload = {
      id: "automated_test_001",
      data: Base64.strict_encode64("Hello from Rails tests!")
    }

    post "/v1/blobs", params: payload.to_json, headers: @headers

    assert_response :created

    get "/v1/blobs/automated_test_001", headers: @headers

    assert_response :success

    response_data = JSON.parse(response.body)

    assert_equal "automated_test_001", response_data["id"]
    assert_equal "Hello from Rails tests!",
                 Base64.strict_decode64(response_data["data"])
    assert_equal 23, response_data["size"]
  end

  test "rejects invalid Base64" do
    post "/v1/blobs",
         params: {
           id: "invalid_test",
           data: "NOT_VALID!!!"
         }.to_json,
         headers: @headers

    assert_response :bad_request
  end

  test "rejects duplicate blob IDs" do
    payload = {
      id: "duplicate_test",
      data: Base64.strict_encode64("First upload")
    }

    post "/v1/blobs", params: payload.to_json, headers: @headers
    assert_response :created

    post "/v1/blobs", params: payload.to_json, headers: @headers
    assert_response :conflict
  end

  test "returns not found for missing blobs" do
    get "/v1/blobs/nonexistent_test", headers: @headers

    assert_response :not_found
  end

  test "creates and retrieves an empty blob" do
    payload = {
      id: "empty_blob_test",
      data: ""
    }

    post "/v1/blobs", params: payload.to_json, headers: @headers

    assert_response :created

    get "/v1/blobs/empty_blob_test", headers: @headers

    assert_response :success

    response_data = JSON.parse(response.body)

    assert_equal 0, response_data["size"]
    assert_equal "", response_data["data"]
  end
end
