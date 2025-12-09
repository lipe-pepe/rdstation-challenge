require 'sidekiq/web'

Rails.application.routes.draw do
  mount Sidekiq::Web => '/sidekiq'
  resources :products
  get "up" => "rails/health#show", as: :rails_health_check

  root "rails/health#show"

  resource :cart, only: [:show]                               # GET /cart

  post "/cart/add_item", to: "carts#add_item"                 # POST /cart/add_item
  delete "/cart/:product_id", to: "carts#remove_product"      # DELETE /cart/:product_id
end
