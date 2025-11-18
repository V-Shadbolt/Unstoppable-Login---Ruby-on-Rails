class ApplicationController < ActionController::Base
  helper_method :current_user, :user_signed_in?

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def user_signed_in?
    current_user.present?
  end

  def authenticate_user!
    unless user_signed_in?
      redirect_to root_path, alert: "Please log in to continue."
    end
  end

  # Refresh access token if expired
  def refresh_access_token
    return unless session[:refresh_token]
    return if session[:token_expires_at] && Time.at(session[:token_expires_at]) > Time.now

    response = HTTParty.post(
      "https://auth.unstoppabledomains.com/oauth2/token",
      body: {
        grant_type: "refresh_token",
        refresh_token: session[:refresh_token],
        client_id: ENV["UNSTOPPABLE_CLIENT_ID"],
        client_secret: ENV["UNSTOPPABLE_CLIENT_SECRET"]
      }
    )

    if response.success?
      token_data = JSON.parse(response.body)
      session[:access_token] = token_data["access_token"]
      session[:token_expires_at] = Time.now.to_i + token_data["expires_in"]
      session[:refresh_token] = token_data["refresh_token"] if token_data["refresh_token"]
    else
      reset_session
    end
  end
end
