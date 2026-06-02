FactoryBot.define do
  factory :quote do
    quote_request
    supplier
    price_pence { 25_00 }
    lead_time_days { 7 }
  end
end
