Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  root "home#index"
  devise_for :users

  resources :products, only: [:index, :show]
  resources :shopping_carts, only: [:show] do
    post "add_product/:product_id", to: "shopping_carts#add_product", as: :add_product
  end
end
