class Cart < ApplicationRecord
  has_many :cart_items, dependent: :destroy

  enum status: { active: "active", abandoned: "abandoned" }

  # Activate back the cart if it is modified
  before_save :reset_status_if_modified

  def set_total_price
    update!(
      total_price: cart_items.sum("total_price")
    )
  end

  private

  def reset_status_if_modified
    if changed? && !saved_change_to_status?
      self.status = "active"
    end
  end
end
