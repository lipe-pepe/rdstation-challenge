class RemoveAbandonedCartsJob
  include Sidekiq::Job

  def perform
    # Finds and destroys carts abandoned for more than 7 days
    carts = Cart.where(status: :abandoned).where("updated_at < ?", 7.days.ago)  
    carts.destroy_all
  end
end
