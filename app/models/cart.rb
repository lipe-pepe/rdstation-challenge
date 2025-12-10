  class Cart < ApplicationRecord
    validates_numericality_of :total_price, greater_than_or_equal_to: 0
      
    has_many :cart_items, dependent: :destroy

    enum status: { active: "active", abandoned: "abandoned" }

    # Activate back the cart if it is modified
    before_save :reset_status, if: :modified_except_status?

    def set_total_price
      update!(
        total_price: cart_items.sum("total_price")
      )
    end

    def mark_as_abandoned
      update!(status: "abandoned")
    end

    def remove_if_abandoned
      # Double check conditions before destroying
      if (self.status == "abandoned" && self.last_interaction_at <= 7.days.ago)
        self.destroy
      end
    end

    private

    def reset_status
        self.status = "active"
    end

    def modified_except_status?
      changed? && !(changed - ["status"]).empty?
    end
  end
