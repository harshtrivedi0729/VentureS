Rails.application.routes.draw do
  namespace :admin do
    get "users/index"
    get "users/approve"
    get "users/reject"
  end
  # Wrap all routes in a locale scope (Supports English & Japanese)
  scope "(:locale)", locale: /en|ja/ do
    # Bootstrap test route (remove if not needed)
    get "bootstrap/test"

    # Contracts & Invoices (Nested)


    # Devise authentication routes (Moved inside locale scope for language support)
    devise_for :users, controllers: {
      sessions: "users/sessions",
      registrations: "users/registrations",
      passwords: "users/passwords",
      confirmations: "users/confirmations",
      unlocks: "users/unlocks"
    }

    get "profile/account", to: "admin/profiles#account", as: :account

    # namespace :admin do
    #   resources :users, only: [:index, :show] do
    #     member do
    #       patch :approve
    #       patch :reject
    #     end
    #   end
    # end

    # namespace :admin do
    #   resources :users, only: [:index, :show, :update, :destroy]
    # end

    namespace :admin do
      resources :users do
        member do
          patch :assign_permissions  # This creates assign_permissions_admin_user_path
          patch :approve
          patch :reject
        end
      end
      resources :profiles,  only: [ :show, :edit, :update ]
      resources :permissions, only: [:index, :update]  # Controller for permissions page

      resources :contracts do
        resources :invoices, only: [ :index, :show, :new, :create, :edit, :update, :destroy ]
        # do
        #   member do
        #     patch :mark_as_paid  # Route to mark an invoice as paid
        #   end
        # end
      end
      # Standalone invoices routes (for managing invoices outside contract context)
      resources :invoices, only: [ :index, :show, :create, :new, :edit, :update, :destroy ] do
        patch :mark_as_paid, on: :member
      end
    end


    # OTP verification routes (Now supports locale-based URLs)
    devise_scope :user do
      get "verify_otp", to: "users/sessions#verify_otp"
      post "confirm_otp", to: "users/sessions#confirm_otp"
    end

    # Health check route
    get "up" => "rails/health#show", as: :rails_health_check

    # Root route (Home Page) now supports locale-based URLs
    root to: "admin/home#index"
    # root to: "admin/home#index"
  end
end
