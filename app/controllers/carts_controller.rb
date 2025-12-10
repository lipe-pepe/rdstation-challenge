class CartsController < ApplicationController
  before_action :set_session_cart
  after_action  :touch_last_interaction, only: [:create, :add_item, :remove_product]

  # GET /carts
  def show
    render json: cart_response(@cart)
  end

  # POST /cart
  def create
    product = Product.find_by(id: params[:product_id])
    return render json: { error: "Product not found" }, status: :bad_request unless product

    existing_item = @cart.cart_items.find_by(product_id: product.id)
    return render json: { error: "Product already in cart" }, status: :unprocessable_entity if existing_item

    @cart.cart_items.create!(product: product, quantity: params[:quantity])
    @cart.set_total_price

    render json: cart_response(@cart), status: :created
  end

  # POST /cart/add_item
  def add_item
    product = Product.find_by(id: params[:product_id])
    return render json: { error: "Product not found" }, status: :bad_request unless product

    cart_item = @cart.cart_items.find_by(product_id: product.id)
    if cart_item
      cart_item.update!(quantity: cart_item.quantity + params[:quantity].to_i)
    else
      @cart.cart_items.create!(product: product, quantity: params[:quantity].to_i)
    end

    render json: cart_response(@cart)
  end

  # DELETE /cart/:product_id
  def remove_product
    cart_item = @cart.cart_items.find_by(product_id: params[:product_id])
    return render json: { error: "Product not found in cart" }, status: :not_found unless cart_item

    cart_item.destroy
    render json: cart_response(@cart)
  end

  private

  # Sets @cart using session or params[:cart_id] (for tests)
  def set_session_cart
  # Use cart_id from params first, then session
  @cart = Cart.find_by(id: params[:cart_id]) || Cart.find_by(id: session[:cart_id])

  unless @cart
    @cart = Cart.create!
    session[:cart_id] = @cart.id
  end
end

  # Formats cart response
  def cart_response(cart)
    {
      id: cart.id,
      products: cart.cart_items.includes(:product).map do |item|
        {
          id: item.product.id,
          name: item.product.name,
          quantity: item.quantity,
          unit_price: item.product.price.to_f,
          total_price: item.total_price.to_f
        }
      end,
      total_price: cart.total_price.to_f
    }
  end

  def touch_last_interaction
    @cart&.update_column(:last_interaction_at, Time.current)
  end
end
