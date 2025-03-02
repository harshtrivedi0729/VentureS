Rails.application.routes.draw do
  # Bootstrap test route (remove if not needed)
  get "bootstrap/test"

  # Contracts & Invoices (Nested)
  resources :contracts do
    resources :invoices, only: [:index, :show, :new, :create, :edit, :update, :destroy] 
    # do
    #   member do
    #     patch :mark_as_paid  # Route to mark an invoice as paid
    #   end
    # end
  end


  # Standalone invoices routes (for managing invoices outside contract context)
  resources :invoices, only: [:index, :show, :create, :new, :edit, :update, :destroy] do
    patch :mark_as_paid, on: :member
  end

  # Devise authentication routes
  devise_for :users, controllers: {
    sessions: 'users/sessions',
    registrations: 'users/registrations',
    passwords: 'users/passwords',
    confirmations: 'users/confirmations',
    unlocks: 'users/unlocks'
  }

  # OTP verification routes
  devise_scope :user do
    get 'verify_otp', to: 'users/sessions#verify_otp'
    post 'confirm_otp', to: 'users/sessions#confirm_otp'
  end

  # Health check route
  get "up" => "rails/health#show", as: :rails_health_check

  # Root route (Home Page)
  root to: "home#index"
end





























# ---------------------------------------------------------------------------------------------------------------------------






# Rails.application.routes.draw do
#   get "bootstrap/test"
#   # devise_for :users
#   resources :contracts, only: [:index, :show, :new, :create, :edit, :update, :destroy] do
#     resources :invoices, only: [:show, :index, :new, :create] do
#       member do
#         # patch :update_status  # Add this route for updating invoice status
#         patch :mark_as_paid  # This updates the invoice status
#       end
#     end
#   end

#   # resources :contracts do
#   #   resources :invoices, only: [:show, :index, :new, :create]
#   # end

#   # resources :contracts do
#   #   resources :invoices do
#   #     member do
#   #       patch :update_status
#   #     end
#   #   end
#   # end
  

#   # Add a standalone invoices route (for listing all invoices)
#   resources :invoices, only: [:index, :show, :new , :edit, :update, :destroy] do
#     patch :mark_as_paid, on: :member
#   end

#   # Devise authentication
#   devise_for :users, controllers: {
#   sessions: 'users/sessions',
#   registrations: 'users/registrations',
#   passwords: 'users/passwords',
#   confirmations: 'users/confirmations',
#   unlocks: 'users/unlocks'
# }

#   # OTP verification 
#   devise_scope :user do
#     get 'verify_otp', to: 'users/sessions#verify_otp'
#     post 'confirm_otp', to: 'users/sessions#confirm_otp'
#   end
#   # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

#   # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
#   # Can be used by load balancers and uptime monitors to verify that the app is live.
#   get "up" => "rails/health#show", as: :rails_health_check


#   # Dashboard route
#   # get 'dashboard', to: 'dashboard#index'

#   # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
#   # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
#   # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

#   # Defines the root path route ("/")
#   # root "posts#index"
#   root to: "home#index"

# end

