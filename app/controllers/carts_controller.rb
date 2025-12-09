class CartsController < ApplicationController
  before_action :load_cart, except: [:create]

  # --------------------------------------------------------------------------------------

  def show
    render json: cart_response(@cart)
  end

  # --------------------------------------------------------------------------------------

  def create
    set_session_cart

    product = find_product(params[:product_id])
    quantity = params[:quantity]

    existing_item = @cart.cart_items.find_by(product_id: product.id)

    if existing_item
      return render json: { error: "Product already in cart" }, status: :unprocessable_entity
    end

    @cart.cart_items.create!(
      product: product,
      quantity: quantity,
    )

    @cart.set_total_price
    render json: cart_response(@cart), status: :created
  end

  # --------------------------------------------------------------------------------------
  
  def add_item
    product = find_product(params[:product_id])
    quantity = params[:quantity].to_i

    cart_item = @cart.cart_items.find_by(product_id: product.id)
    if cart_item
      cart_item.update!(quantity: cart_item.quantity + quantity)
    else
      @cart.cart_items.create!(
        product: product,
        quantity: quantity
      )
    end

    render json: cart_response(@cart)
  end

  # --------------------------------------------------------------------------------------

  def remove_product
    cart_item = @cart.cart_items.find_by(product_id: params[:product_id])

    unless cart_item
      return render json: { error: "Product not found in cart" }, status: :not_found
    end

    cart_item.destroy

    render json: cart_response(@cart)

  end

  # --------------------------------------------------------------------------------------

  def set_session_cart
    # If there is a session cart, gets it
    if session[:cart_id]
      @cart = Cart.find_by(id: session[:cart_id])
    end

    # If there's not a session cart, creates it
    unless @cart
      @cart = Cart.create!
      session[:cart_id] = @cart.id
    end
  end

  def load_cart
    @cart = Cart.find_by(id: session[:cart_id])
    return render json: { error: "No cart found" }, status: :not_found unless @cart
  end

  # --------------------------------------------------------------------------------------

  def find_product(product_id)
    product = Product.find_by(id: product_id)
    unless product
      render json: { error: "Product not found" }, status: :not_found
      return nil
    end
    product
  end

  # --------------------------------------------------------------------------------------

  # Formats the cart for the endpoint responses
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
end
