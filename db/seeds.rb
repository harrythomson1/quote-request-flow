# Reference data for the quote flow: the materials a customer can request a
# quote for, and the suppliers who respond. Idempotent, so `bin/rails db:seed`
# can be run repeatedly without creating duplicates.

materials = [
  { name: "Concrete blocks",    unit: "pallet" },
  { name: "Ready-mix concrete", unit: "m³" },
  { name: "Building sand",      unit: "tonne" },
  { name: "Steel rebar",        unit: "tonne" },
  { name: "Insulation board",   unit: "pack" }
]
materials.each do |attrs|
  Material.find_or_create_by!(name: attrs[:name]) { |m| m.unit = attrs[:unit] }
end

[ "Travis Perkins", "Jewson", "BuildBase", "MP Moran" ].each do |name|
  Supplier.find_or_create_by!(name: name)
end

# A demo request with a spread of supplier quotes, so there's something to see
# on first run. Only created when there are no requests yet.
if QuoteRequest.none?
  request = QuoteRequest.create!(
    material: Material.find_by!(name: "Ready-mix concrete"),
    quantity: 12,
    delivery_postcode: "M1 2AB",
    customer_name: "Sam Foreman",
    customer_email: "sam@example.com",
    notes: "Pour scheduled for the 15th — need it on site the day before."
  )

  [ [ "Travis Perkins", 92_50, 3 ], [ "Jewson", 88_00, 5 ], [ "BuildBase", 95_00, 1 ] ].each do |name, pence, days|
    request.quotes.create!(supplier: Supplier.find_by!(name: name), price_pence: pence, lead_time_days: days)
  end
end

puts "Seeded #{Material.count} materials, #{Supplier.count} suppliers, #{QuoteRequest.count} request(s)."
