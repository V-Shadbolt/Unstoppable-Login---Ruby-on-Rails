# Rails + Unstoppable Domains OAuth Demo

A minimal Ruby on Rails application demonstrating OAuth authentication with Unstoppable Domains. Users can log in with their Web3 domains (e.g., `yourname.crypto`, `yourname.x`) instead of traditional usernames and passwords.

## Prerequisites

- Ruby 3.4.7
- Rails 8.1.1
- SQLite3
- An Unstoppable Domains OAuth application ([create one here](https://dashboard.unstoppabledomains.com))

## Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/V-Shadbolt/Unstoppable-Login---Ruby-on-Rails
   cd rails-demo
   ```

2. **Install dependencies**
   ```bash
   bundle install
   ```

3. **Set up the database**
   ```bash
   rails db:create
   rails db:migrate
   ```

4. **Create an Unstoppable Domains OAuth Client**
   
   Follow these steps to set up your OAuth client:

   a. Visit the [Unstoppable Domains Dashboard](https://dashboard.unstoppabledomains.com) and create a new client

   b. Under the **"Branding"** tab, change the "Client Name" to the name of your app

   c. Under the **"Login"** tab, set up a redirect URL that points to your server:
      ```
      http://localhost:3000/auth/unstoppable/callback
      ```
      (For production, use your production URL like `https://yourapp.com/auth/unstoppable/callback`)

   d. Navigate to the **"Advanced"** tab and, under "Token Endpoint Authentication Method", choose **"Client Secret Post"**

   e. Click **"Confirm Changes"**

   f. Navigate back to the **"Login"** tab and copy your **Client ID** and **Client Secret**

5. **Configure environment variables**
   
   Create a `.env` file in the root directory and paste your credentials:
   ```bash
   UNSTOPPABLE_CLIENT_ID=your_client_id_from_dashboard
   UNSTOPPABLE_CLIENT_SECRET=your_client_secret_from_dashboard
   ```

## Usage

1. **Start the Rails server**
   ```bash
   rails server
   ```

2. **Open your browser**
   
   Navigate to `http://localhost:3000`

3. **Click "Login with Unstoppable"**
   
   You'll be redirected to Unstoppable Domains to authorize the application.

4. **Authorize and return**
   
   After authorization, you'll be redirected back to the app and logged in!

## Project Structure

Here are the essential files for Unstoppable authentication:

```
├── Gemfile                           # Dependencies (omniauth, jwt, httparty)
├── app/
│   ├── controllers/
│   │   ├── application_controller.rb # Session helpers (current_user, etc.)
│   │   └── sessions_controller.rb    # OAuth callback handler
│   └── models/
│       └── user.rb                   # User model with OAuth methods
├── config/
│   ├── initializers/
│   │   └── omniauth.rb              # OmniAuth configuration
│   └── routes.rb                     # OAuth routes
├── db/
│   └── migrate/
│       └── *_create_users.rb         # User table migration
└── lib/
    └── omniauth/
        └── strategies/
            └── unstoppable.rb        # Custom OAuth2 strategy
```

## How It Works

1. **User clicks "Login with Unstoppable"** → Redirects to `/auth/unstoppable`
2. **OmniAuth middleware intercepts** → Redirects to Unstoppable Domains OAuth
3. **User authorizes on Unstoppable** → Redirects back to `/auth/unstoppable/callback`
4. **SessionsController handles callback** → Exchanges code for tokens
5. **User created/updated** → Session established with user data
6. **User redirected to homepage** → Logged in with domain and wallet info

## User Data Stored

After authentication, the following data is available:

- Unstoppable Domain (e.g., `yourname.crypto`)
- Wallet Address (e.g., `0x123...`)
- Email (optional)
- Name (optional)
- Avatar URL (optional)
- Access Token & Refresh Token
- EIP-4361 signature data

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/auth/unstoppable` | Initiates OAuth flow |
| GET/POST | `/auth/unstoppable/callback` | OAuth callback handler |
| GET | `/auth/failure` | OAuth failure handler |
| DELETE | `/logout` | Logs out user and revokes tokens |

## Customization

### Change OAuth Scope

Edit `config/initializers/omniauth.rb`:

```ruby
provider :unstoppable,
  ENV['UNSTOPPABLE_CLIENT_ID'],
  ENV['UNSTOPPABLE_CLIENT_SECRET'],
  scope: 'openid wallet email:optional profile:optional'
```

Available scopes: `openid`, `wallet`, `email:optional`, `profile:optional`

### Add Custom User Fields

1. Generate a migration:
   ```bash
   rails g migration AddCustomFieldsToUsers
   ```

2. Edit the migration and run:
   ```bash
   rails db:migrate
   ```

3. Update `app/models/user.rb` in the `from_unstoppable_auth` method

## Deployment

For production deployment:

1. Set environment variables on your hosting platform
2. Update the redirect URI in your Unstoppable Domains dashboard
3. Ensure `RAILS_MASTER_KEY` is set for encrypted credentials
4. User tokens will be automatically encrypted in production

## Troubleshooting

### "Invalid redirect_uri" error
- Make sure the redirect URI in your `.env` matches exactly what's configured in your Unstoppable Domains dashboard
- For production, update to your production URL

### "Authentication failed" error
- Verify your `UNSTOPPABLE_CLIENT_ID` and `UNSTOPPABLE_CLIENT_SECRET` are correct
- Check the Rails logs for detailed error messages

## Resources

- [Unstoppable Domains Developer Docs](https://docs.unstoppabledomains.com/)
- [OmniAuth Documentation](https://github.com/omniauth/omniauth)
- [Rails OAuth Guide](https://guides.rubyonrails.org/)

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

**Built with ❤️ for the Web3 community**
