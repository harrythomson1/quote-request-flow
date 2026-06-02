FactoryBot.define do
  factory :quote do
    quote_request
    supplier
    price_pence { 25_00 }
    lead_time_days { 7 }

    trait :other_supplier do
      supplier { nil }
      other_supplier_name { "Independent Aggregates Ltd" }
    end
  end
end
