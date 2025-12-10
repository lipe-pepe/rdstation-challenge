require 'rails_helper'

RSpec.describe "/carts", type: :request do
  describe "GET /cart" do
    let(:product) { create(:product) }

    before do
      # Adds 1 item to test the return
      post cart_url,
          params: { product_id: product.id, quantity: 2 },
          as: :json
    end

    it "returns the current cart as JSON" do
      get cart_url, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to match(a_string_including("application/json"))

      body = JSON.parse(response.body)
      expect(body).to have_key("products")
      expect(body["products"].first["id"]).to eq(product.id)
      expect(body["products"].first["quantity"]).to eq(2)
    end
  end

  describe "POST /cart" do
    let(:product) { create(:product) }

    context "when the product does NOT exist" do
      it "returns bad_request" do
        post cart_url, params: { product_id: 999_999, quantity: 2 }, as: :json

        expect(response).to have_http_status(:bad_request)
        expect(JSON.parse(response.body)["error"]).to eq("Product not found")
      end
    end

    context "when the product is NOT in the cart yet" do
      it "creates a new cart item" do
        expect {
          post cart_url, params: { product_id: product.id, quantity: 2 }, as: :json
        }.to change(CartItem, :count).by(1)

        expect(response).to have_http_status(:created)
        body = JSON.parse(response.body)

        expect(body).to have_key("products")
        expect(body["products"].first["id"]).to eq(product.id)
        expect(body["products"].first["quantity"]).to eq(2)
      end
    end

    context "when the product is already in the cart" do
      before do
        post cart_url, params: { product_id: product.id, quantity: 1 }, as: :json
      end

      it "returns unprocessable_entity" do
        post cart_url, params: { product_id: product.id, quantity: 1 }, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)["error"]).to eq("Product already in cart")
      end
    end
  end

  describe "POST /add_items" do
    let(:cart) { create(:cart) }
    let(:product) { create(:product) }
    let!(:cart_item) { create(:cart_item, cart: cart, product: product, quantity: 1) }

    # Set the cart_id in params to simulate the session cart
    let(:params) { { cart_id: cart.id, product_id: product.id, quantity: 1 } }

    context 'when the product already is in the cart' do

      it 'updates the quantity of the existing item in the cart' do
        post '/cart/add_item', params: params, as: :json
        expect(response).to have_http_status(:ok)
        expect(cart_item.reload.quantity).to eq(2)
      end
    end
  end

  describe "DELETE /cart/1" do
    let(:product) { create(:product) }

    before do
      post cart_url,
           params: { product_id: product.id, quantity: 1 },
           as: :json
    end

    context "when the product is in the cart" do
      it "removes the cart item" do
        expect {
          delete "/cart/#{product.id}", as: :json
        }.to change(CartItem, :count).by(-1)
      end

      it "updates last_interaction_at after removing a product" do
        cart = Cart.find(session[:cart_id])
        old_timestamp = cart.last_interaction_at

        delete "/cart/#{product.id}", as: :json

        cart.reload
        expect(cart.last_interaction_at).to be > old_timestamp
      end
    end

    context "when the product is NOT in the cart" do
      it "returns not_found or bad_request" do
        delete "/cart/#{product.id}", as: :json
        delete "/cart/#{product.id}", as: :json

        expect(response).to have_http_status(:not_found).or have_http_status(:bad_request)
      end
    end
  end
end
