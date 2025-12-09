class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product

  before_save :set_total_price

  after_save :update_cart_total
  after_destroy :update_cart_total

  def set_total_price
    self.total_price = self.product.price * self.quantity
  end

  def update_cart_total
    cart.set_total_price
  end
end
