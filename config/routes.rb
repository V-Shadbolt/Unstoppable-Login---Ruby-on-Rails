Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#index"

  # OmniAuth routes for Unstoppable Domains
  get '/auth/:provider/callback', to: 'sessions#create'
  post '/auth/:provider/callback', to: 'sessions#create' # Some OAuth flows use POST
  get '/auth/failure', to: 'sessions#failure'
  
  # Session management
  delete '/logout', to: 'sessions#destroy'
  get '/auth/unstoppable', to: 'sessions#unstoppable'

  # API routes for token exchange (for popup flow)
  namespace :api do
    post 'unstoppable/token', to: 'unstoppable#token'
    get 'unstoppable/user', to: 'unstoppable#user'
  end
end