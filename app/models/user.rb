class User < ApplicationRecord
    validates :unstoppable_domain, presence: true, uniqueness: true
    validates :wallet_address, presence: true
  
    # Encrypt sensitive token data in production
    if Rails.env.production?
      encrypts :access_token
      encrypts :refresh_token
    end
  
    # Create or update user from Unstoppable OAuth data
    def self.from_unstoppable_auth(auth_hash)
      domain = auth_hash.info.domain
      wallet = auth_hash.info.wallet_address
  
      user = find_or_initialize_by(unstoppable_domain: domain)
      
      user.assign_attributes(
        wallet_address: wallet,
        email: auth_hash.info.email,
        name: auth_hash.info.name,
        nickname: auth_hash.info.nickname,
        avatar_url: auth_hash.info.image,
        email_verified: auth_hash.info.verified,
        wallet_type_hint: auth_hash.extra['wallet_type_hint'],
        eip4361_message: auth_hash.extra['eip4361_message'],
        eip4361_signature: auth_hash.extra['eip4361_signature'],
        access_token: auth_hash.credentials.token,
        refresh_token: auth_hash.credentials.refresh_token,
        token_expires_at: Time.at(auth_hash.credentials.expires_at)
      )
  
      user.save
      user
    end
  
    # Get user info from Unstoppable API
    def fetch_user_info
      return nil unless access_token
  
      response = HTTParty.get(
        'https://auth.unstoppabledomains.com/userinfo',
        headers: { 'Authorization' => "Bearer #{access_token}" }
      )
  
      response.success? ? JSON.parse(response.body) : nil
    end
  
    # Check if token needs refresh
    def token_expired?
      token_expires_at.nil? || token_expires_at < Time.now
    end
  
    # Refresh the access token
    def refresh_token!
      return false unless refresh_token
  
      response = HTTParty.post(
        'https://auth.unstoppabledomains.com/oauth2/token',
        body: {
          grant_type: 'refresh_token',
          refresh_token: refresh_token,
          client_id: ENV['UNSTOPPABLE_CLIENT_ID'],
          client_secret: ENV['UNSTOPPABLE_CLIENT_SECRET']
        }
      )
  
      if response.success?
        token_data = JSON.parse(response.body)
        update(
          access_token: token_data['access_token'],
          refresh_token: token_data['refresh_token'] || refresh_token,
          token_expires_at: Time.now + token_data['expires_in'].seconds
        )
      else
        false
      end
    end
  
    # Display name priority: name > nickname > domain
    def display_name
      name.presence || nickname.presence || unstoppable_domain
    end
  
    # Short wallet address for display
    def short_wallet_address
      return nil unless wallet_address
      "#{wallet_address[0..5]}...#{wallet_address[-4..]}"
    end
  end