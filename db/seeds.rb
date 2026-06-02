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

["Travis Perkins", "Jewson", "BuildBase", "MP Moran"].each do |name|
  Supplier.find_or_create_by!(name: name)
end

puts "Seeded #{Material.count} materials and #{Supplier.count} suppliers."
