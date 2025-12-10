class RemoveAbandonedCartsJob
  include Sidekiq::Job

  def perform
    # Finds and destroys carts abandoned for more than 7 days
    carts = Cart.where(status: :abandoned).where("last_interaction_at < ?", 7.days.ago)  
    carts.each do |cart|
      cart.remove_if_abandoned
    end
  end
end
