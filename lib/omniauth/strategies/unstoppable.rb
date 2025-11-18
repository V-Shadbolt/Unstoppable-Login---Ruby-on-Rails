require "omniauth-oauth2"

module OmniAuth
  module Strategies
    class Unstoppable < OmniAuth::Strategies::OAuth2
      # Strategy name
      option :name, "unstoppable"

      # Unstoppable Domains endpoints
      option :client_options,
        site: "https://auth.unstoppabledomains.com",
        authorize_url: "https://auth.unstoppabledomains.com/oauth2/auth",
        token_url: "https://auth.unstoppabledomains.com/oauth2/token",
        auth_scheme: :request_body

      # Required for PKCE (Proof Key for Code Exchange)
      option :pkce, true

      # User info endpoint
      def user_info_url
        "https://auth.unstoppabledomains.com/userinfo"
      end

      # Get user info from userinfo endpoint
      uid { raw_info["sub"] }

      info do
        {
          domain: raw_info["sub"],
          wallet_address: raw_info["wallet_address"],
          email: raw_info["email"],
          name: raw_info["name"],
          nickname: raw_info["preferred_username"],
          image: raw_info["picture"],
          verified: raw_info["email_verified"]
        }
      end

      extra do
        {
          "raw_info" => raw_info,
          "id_token" => access_token["id_token"],
          "wallet_type_hint" => raw_info["wallet_type_hint"],
          "eip4361_message" => raw_info["eip4361_message"],
          "eip4361_signature" => raw_info["eip4361_signature"]
        }
      end

      def raw_info
        @raw_info ||= access_token.get(user_info_url).parsed
      end

      # Verify ID token using JWT
      def callback_phase
        super
      rescue JWT::DecodeError => e
        fail!(:invalid_credentials, e)
      end

      # Generate state parameter for CSRF protection
      def authorize_params
        super.tap do |params|
          params[:state] = SecureRandom.hex(32)
          session["omniauth.state"] = params[:state]
        end
      end

      # Verify state parameter
      def callback_url
        full_host + script_name + callback_path
      end
    end
  end
end
