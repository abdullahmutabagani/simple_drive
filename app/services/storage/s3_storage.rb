require "net/http"
require "uri"
require "openssl"
require "digest"
require "time"

class S3Storage < StorageAdapter
  def initialize
    @bucket = ENV.fetch("S3_BUCKET")
    @region = ENV.fetch("AWS_REGION")
    @access_key = ENV.fetch("AWS_ACCESS_KEY_ID")
    @secret_key = ENV.fetch("AWS_SECRET_ACCESS_KEY")
  end

  def store(id, data)
    request(:put, id, data)
  end

  def retrieve(id)
    request(:get, id)
  end

  private

  def request(method, id, data = "")
    key = Digest::SHA256.hexdigest(id)
    host = "#{@bucket}.s3.#{@region}.amazonaws.com"
    path = "/#{key}"
    uri = URI("https://#{host}#{path}")

    payload_hash = Digest::SHA256.hexdigest(data)
    amz_date = Time.now.utc.strftime("%Y%m%dT%H%M%SZ")
    date_stamp = Time.now.utc.strftime("%Y%m%d")

    headers = {
      "host" => host,
      "x-amz-content-sha256" => payload_hash,
      "x-amz-date" => amz_date
    }

    signed_headers = headers.keys.sort.join(";")

    canonical_headers = headers.sort.map do |name, value|
      "#{name}:#{value}\n"
    end.join

    canonical_request = [
      method.to_s.upcase,
      path,
      "",
      canonical_headers,
      signed_headers,
      payload_hash
    ].join("\n")

    scope = "#{date_stamp}/#{@region}/s3/aws4_request"

    string_to_sign = [
      "AWS4-HMAC-SHA256",
      amz_date,
      scope,
      Digest::SHA256.hexdigest(canonical_request)
    ].join("\n")

    signing_key = OpenSSL::HMAC.digest(
      "sha256",
      OpenSSL::HMAC.digest(
        "sha256",
        OpenSSL::HMAC.digest(
          "sha256",
          OpenSSL::HMAC.digest(
            "sha256",
            "AWS4#{@secret_key}",
            date_stamp
          ),
          @region
        ),
        "s3"
      ),
      "aws4_request"
    )

    signature = OpenSSL::HMAC.hexdigest(
      "sha256",
      signing_key,
      string_to_sign
    )

    authorization = [
      "AWS4-HMAC-SHA256 Credential=#{@access_key}/#{scope}",
      "SignedHeaders=#{signed_headers}",
      "Signature=#{signature}"
    ].join(", ")

    http_request =
      if method == :put
        Net::HTTP::Put.new(uri)
      else
        Net::HTTP::Get.new(uri)
      end

    headers.each do |name, value|
      http_request[name] = value
    end

    http_request["Authorization"] = authorization
    http_request.body = data if method == :put

    response = Net::HTTP.start(
      uri.hostname,
      uri.port,
      use_ssl: true
    ) do |http|
      http.request(http_request)
    end

    unless response.is_a?(Net::HTTPSuccess)
      raise "S3 error #{response.code}: #{response.body}"
    end

    method == :get ? response.body : true
  end
end
