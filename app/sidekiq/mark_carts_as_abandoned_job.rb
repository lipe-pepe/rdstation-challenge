class MarkCartsAsAbandonedJob
  include Sidekiq::Job

  def perform
    # Finds and updates active carts where the last update_at was more than 3 hours ago
    carts = Cart.where(status: :active).where("updated_at < ?", 3.hours.ago)  
    carts.update_all(status: :abandoned) 
  end
end
