require Rails.root.join("lib", "omniauth", "strategies", "unstoppable")

puts "=" * 50
puts "Loading Unstoppable OAuth Config"
puts "Client ID: #{ENV['UNSTOPPABLE_CLIENT_ID']&.slice(0, 10)}..."
puts "Client Secret present: #{ENV['UNSTOPPABLE_CLIENT_SECRET'].present?}"
puts "=" * 50

Rails.application.config.middleware.use OmniAuth::Builder do
  provider :unstoppable,
    ENV["UNSTOPPABLE_CLIENT_ID"],
    ENV["UNSTOPPABLE_CLIENT_SECRET"],
    scope: ENV["UNSTOPPABLE_AUTHORIZE_SCOPE"],
    client_options: {
      site: "https://auth.unstoppabledomains.com",
      authorize_url: "https://auth.unstoppabledomains.com/oauth2/auth",
      token_url: "https://auth.unstoppabledomains.com/oauth2/token"
    },
    redirect_uri: ENV["UNSTOPPABLE_REDIRECT_URI"]
end

# Configure OmniAuth settings
OmniAuth.config.allowed_request_methods = [ :post, :get ]
OmniAuth.config.silence_get_warning = true
