FactoryBot.define do
  factory :quote_request do
    material
    quantity { 10 }
    delivery_postcode { "SW1A 1AA" }
    customer_name { "Alex Builder" }
    customer_email { "alex@example.com" }
  end
end
