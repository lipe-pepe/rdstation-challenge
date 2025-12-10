FactoryBot.define do
  factory :product do
    name { "Product #{SecureRandom.hex(3)}" }
    price { 10.0 }
  end
end