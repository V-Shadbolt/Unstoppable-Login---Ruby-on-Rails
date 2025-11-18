class SessionsController < ApplicationController
    skip_before_action :verify_authenticity_token, only: [:create]
  
    # Initiate OAuth flow
    def unstoppable
      # This will redirect to OmniAuth which handles the OAuth flow
      redirect_to '/auth/unstoppable', allow_other_host: true
    end
  
    # OAuth callback - called after user authorizes
    def create
      begin
        auth_hash = request.env['omniauth.auth']
        
        # Debug: Log what we received
        Rails.logger.info "=" * 50
        Rails.logger.info "Auth Hash received:"
        Rails.logger.info "Provider: #{auth_hash&.provider}"
        Rails.logger.info "UID: #{auth_hash&.uid}"
        Rails.logger.info "Info: #{auth_hash&.info&.to_hash}"
        Rails.logger.info "Credentials: #{auth_hash&.credentials&.to_hash}"
        Rails.logger.info "=" * 50
        
        unless auth_hash
          redirect_to root_path, alert: 'Authentication failed. No auth data received.'
          return
        end
        
        # Get the ID token (might be nil for some OAuth flows)
        id_token = auth_hash.credentials&.token || auth_hash.credentials&.id_token
        
        # Optional: Verify the ID token if present
        if id_token
          begin
            verified_token = verify_id_token(id_token)
            Rails.logger.info "ID token verified: #{verified_token}"
          rescue => e
            Rails.logger.warn "ID token verification failed: #{e.message}"
            # Continue anyway - we can still use the auth_hash data
          end
        end
        
        # Find or create user from auth data
        user = User.from_unstoppable_auth(auth_hash)
        
        if user.persisted?
          # Store session
          session[:user_id] = user.id
          session[:wallet_address] = auth_hash.info.wallet_address
          session[:unstoppable_domain] = auth_hash.info.domain
          
          # Store tokens if available
          if auth_hash.credentials
            session[:access_token] = auth_hash.credentials.token
            session[:refresh_token] = auth_hash.credentials.refresh_token if auth_hash.credentials.refresh_token
            session[:token_expires_at] = auth_hash.credentials.expires_at if auth_hash.credentials.expires_at
          end
          
          Rails.logger.info "User logged in successfully: #{user.unstoppable_domain}"
          redirect_to root_path, notice: "Welcome, #{user.unstoppable_domain}!"
        else
          Rails.logger.error "User could not be saved: #{user.errors.full_messages}"
          redirect_to root_path, alert: 'Authentication failed. Could not create user.'
        end
        
      rescue StandardError => e
        Rails.logger.error "Authentication error: #{e.message}"
        Rails.logger.error e.backtrace.join("\n")
        redirect_to root_path, alert: "Authentication failed: #{e.message}"
      end
    end
  
    # OAuth failure callback
    def failure
      error_message = params[:message] || 'Authentication failed'
      Rails.logger.error "OAuth failure: #{error_message}"
      redirect_to root_path, alert: "Login failed: #{error_message}"
    end
  
    # Logout
    def destroy
      # Revoke tokens if needed
      revoke_unstoppable_tokens if session[:access_token]
      
      # Clear session
      reset_session
      
      redirect_to root_path, notice: 'Successfully logged out.'
    end
  
    private
  
    def verify_id_token(id_token)
      return nil if id_token.nil? || id_token.empty?
      
      # Fetch JWKS from Unstoppable
      jwks_uri = 'https://auth.unstoppabledomains.com/.well-known/jwks.json'
      jwks_response = HTTParty.get(jwks_uri)
      jwks_keys = JSON.parse(jwks_response.body)['keys']
      
      # Decode and verify token
      JWT.decode(
        id_token,
        nil,
        true,
        {
          algorithms: ['RS256'],
          jwks: { keys: jwks_keys },
          verify_iss: true,
          iss: 'https://auth.unstoppabledomains.com',
          verify_aud: true,
          aud: ENV['UNSTOPPABLE_CLIENT_ID']
        }
      ).first
    rescue JWT::DecodeError => e
      Rails.logger.error "JWT verification failed: #{e.message}"
      nil  # Return nil instead of raising
    end
  
    def revoke_unstoppable_tokens
      return unless session[:access_token]
  
      begin
        HTTParty.post(
          'https://auth.unstoppabledomains.com/oauth2/revoke',
          body: {
            token: session[:access_token],
            client_id: ENV['UNSTOPPABLE_CLIENT_ID'],
            client_secret: ENV['UNSTOPPABLE_CLIENT_SECRET']
          }
        )
      rescue StandardError => e
        Rails.logger.error "Token revocation failed: #{e.message}"
      end
    end
  end