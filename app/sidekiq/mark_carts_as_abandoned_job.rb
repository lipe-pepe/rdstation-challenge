class MarkCartsAsAbandonedJob
  include Sidekiq::Job

  def perform
    # Finds and updates active carts where the last interaction was more than 3 hours ago
    carts = Cart.where(status: :active).where("last_interaction_at < ?", 3.hours.ago)  
    carts.each do |cart|
      cart.mark_as_abandoned
    end
  end
end
