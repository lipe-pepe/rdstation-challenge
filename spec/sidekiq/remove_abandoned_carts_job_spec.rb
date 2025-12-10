require 'rails_helper'

RSpec.describe RemoveAbandonedCartsJob, type: :job do
  describe "#perform" do
    let!(:active_cart)  { Cart.create(status: :active, last_interaction_at: 8.days.ago) }
    let!(:abandoned_new_cart)  { Cart.create(status: :abandoned, last_interaction_at: 2.days.ago) }
    let!(:abandoned_old_cart)  { Cart.create(status: :abandoned, last_interaction_at: 7.days.ago) }

    it "removes only abandoned carts for more than 7 days" do
      # Cart model callbacks activates it after saving and creating, so we must mark desired carts as abandoned again
      abandoned_new_cart.mark_as_abandoned
      abandoned_old_cart.mark_as_abandoned
      
      expect { described_class.new.perform }.to change { Cart.count }.by(-1)
    end
  end
end