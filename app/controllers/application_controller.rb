class ApplicationController < ActionController::API
  before_action :authenticate_request

  private

  def authenticate_request
    token = ENV["API_BEARER_TOKEN"]
    authorization = request.headers["Authorization"]

    unless token.present? &&
           authorization.present? &&
           authorization.start_with?("Bearer ") &&
           ActiveSupport::SecurityUtils.secure_compare(
             authorization.delete_prefix("Bearer "),
             token
           )
      render json: { error: "Unauthorized" },
             status: :unauthorized
    end
  end
end