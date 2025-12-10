require 'rails_helper'

RSpec.describe CartItem, type: :model do
  let(:cart) { create(:cart) }
  let(:product) { create(:product, price: 10.0) }

  describe "before_save" do
    it "calculates total_price based on its product" do
      cart_item = build(:cart_item, cart: cart, product: product, quantity: 3)
      cart_item.save!
      expect(cart_item.total_price).to eq(30.0)
    end
  end

  describe "after_save" do
    it "updates the cart's total price" do
      cart_item = build(:cart_item, cart: cart, product: product, quantity: 2)
      expect(cart).to receive(:set_total_price)
      cart_item.save!
    end
  end

  describe "after_destroy" do
    it "updates the cart's total price after destruction" do
      cart_item = create(:cart_item, cart: cart, product: product, quantity: 2)
      expect(cart).to receive(:set_total_price)
      cart_item.destroy
    end
  end
end
