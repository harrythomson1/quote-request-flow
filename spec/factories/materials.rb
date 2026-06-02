FactoryBot.define do
  factory :material do
    sequence(:name) { |n| "Material #{n}" }
    unit { "pallet" }
  end
end
