require 'rails_helper'

RSpec.describe MarkCartsAsAbandonedJob, type: :job do
  describe "#perform" do
    let!(:active_old_cart)  { Cart.create(status: :active, last_interaction_at: 4.hours.ago) }
    let!(:active_new_cart)  { Cart.create(status: :active, last_interaction_at: 1.hour.ago) }
    let!(:abandoned_cart)   { Cart.create(status: :abandoned, last_interaction_at: 10.hours.ago) }

    it "marks only old active carts as abandoned" do
      described_class.new.perform

      expect(active_old_cart.reload.status).to eq("abandoned")
      expect(active_new_cart.reload.status).to eq("active")
      expect(abandoned_cart.reload.status).to eq("abandoned")
    end
  end
end
