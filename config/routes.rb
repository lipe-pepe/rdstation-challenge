require 'sidekiq/web'

Rails.application.routes.draw do
  mount Sidekiq::Web => '/sidekiq'
  resources :products
  get "up" => "rails/health#show", as: :rails_health_check

  root "rails/health#show"

  # GET /cart
  # POST /cart
  resource :cart, only: [:show, :create]                    

  post "/cart/add_item", to: "carts#add_item"                 # POST /cart/add_item
  delete "/cart/:product_id", to: "carts#remove_product"      # DELETE /cart/:product_id
end
