Rails.application.routes.draw do
  namespace :admin do
    get "users/index"
    get "users/approve"
    get "users/reject"
  end

  # Wrap all routes in a locale scope (Supports English & Japanese)
  scope "(:locale)", locale: /en|ja/ do
    get "bootstrap/test"

    # Devise authentication routes
    devise_for :users, controllers: {
      sessions: "users/sessions",
      registrations: "users/registrations",
      passwords: "users/passwords",
      confirmations: "users/confirmations",
      unlocks: "users/unlocks"
    }

    get "profile/account", to: "admin/profiles#account", as: :account

    namespace :admin do
      resources :users do
        member do
          patch :assign_permissions
          patch :approve
          patch :reject
        end
      end

      resources :profiles, only: [:show, :edit, :update]
      resources :permissions, only: [:index, :update]

      resources :contracts do
        resources :invoices, only: [:index, :show, :new, :create, :edit, :update, :destroy]
      end

      resources :invoices, only: [:index, :show, :create, :new, :edit, :update, :destroy] do
        patch :mark_as_paid, on: :member
      end

      # Forms now correctly handle submissions & nested resources
      resources :forms do
        member do
          patch :approve
          patch :reject
          post :submit_form
        end

        # Questions nested under forms
        resources :questions, only: [:new, :create] do
          collection do
            # AJAX action to load appropriate option fields based on question type.
            get :load_options
          end
          # Answers nested inside questions
          resources :question_answers, only: [:new, :create]
        end
      end
    end

    # Add standalone question_answers route outside admin (if needed)
    resources :question_answers, only: [:new, :create]

    # OTP verification routes
    devise_scope :user do
      get "verify_otp", to: "users/sessions#verify_otp"
      post "confirm_otp", to: "users/sessions#confirm_otp"
    end

    # Health check route
    get "up" => "rails/health#show", as: :rails_health_check

    # Root route
    root to: "admin/home#index"
  end
end


























# Rails.application.routes.draw do
#   namespace :admin do
#     get "users/index"
#     get "users/approve"
#     get "users/reject"
#   end

#   # Wrap all routes in a locale scope (Supports English & Japanese)
#   scope "(:locale)", locale: /en|ja/ do
#     get "bootstrap/test"

#     # Devise authentication routes
#     devise_for :users, controllers: {
#       sessions: "users/sessions",
#       registrations: "users/registrations",
#       passwords: "users/passwords",
#       confirmations: "users/confirmations",
#       unlocks: "users/unlocks"
#     }

#     get "profile/account", to: "admin/profiles#account", as: :account

#     namespace :admin do
#       resources :users do
#         member do
#           patch :assign_permissions
#           patch :approve
#           patch :reject
#         end
#       end

#       resources :profiles, only: [:show, :edit, :update]
#       resources :permissions, only: [:index, :update]

#       resources :contracts do
#         resources :invoices, only: [:index, :show, :new, :create, :edit, :update, :destroy]
#       end

#       resources :invoices, only: [:index, :show, :create, :new, :edit, :update, :destroy] do
#         patch :mark_as_paid, on: :member
#       end

#       # ✅ Forms now correctly handle submissions & nested resources
#       resources :forms do
#         member do
#           patch :approve
#           patch :reject
#           post :submit_form
#         end

#         # ✅ Questions nested under forms
#         resources :questions do
#           # ✅ Answers correctly nested inside questions
#           resources :question_answers, only: [:new, :create]
#         end
#       end
#     end

#     # ✅ Add standalone question_answers route outside admin (if needed)
#     resources :question_answers, only: [:new, :create]

#     # OTP verification routes
#     devise_scope :user do
#       get "verify_otp", to: "users/sessions#verify_otp"
#       post "confirm_otp", to: "users/sessions#confirm_otp"
#     end

#     # Health check route
#     get "up" => "rails/health#show", as: :rails_health_check

#     # Root route
#     root to: "admin/home#index"
#   end
# end
