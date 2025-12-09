class CartsController < ApplicationController
  before_action :set_session_cart

  # --------------------------------------------------------------------------------------

  def show
    render json: cart_response(@cart)
  end

  # --------------------------------------------------------------------------------------
  
  def add_item
    product = Product.find(params[:product_id])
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

  # --------------------------------------------------------------------------------------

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
