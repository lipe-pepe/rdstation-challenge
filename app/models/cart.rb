class Cart < ApplicationRecord
  has_many :cart_items, dependent: :destroy

  def set_total_price
    update!(
      total_price: cart_items.sum("total_price")
    )
  end
  # TODO: lógica para marcar o carrinho como abandonado e remover se abandonado
end
