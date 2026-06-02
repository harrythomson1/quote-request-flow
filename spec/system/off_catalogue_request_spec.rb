require "rails_helper"

RSpec.describe "Requesting an unlisted material", type: :system do
  it "reveals the free-text fields when 'Other' is chosen and submits the request" do
    create(:material, name: "Ready-mix concrete", unit: "m³")

    visit new_quote_request_path

    # The free-text fields stay hidden until "Other" is chosen in the dropdown.
    expect(page).to have_no_field("Material name")

    select "Other (not listed)", from: "Material"

    fill_in "Material name", with: "Reclaimed Victorian bricks"
    fill_in "Unit", with: "pallet"
    fill_in "Quantity", with: 200
    fill_in "Delivery postcode", with: "BS1 4ST"
    fill_in "Your name", with: "Pat Mason"
    fill_in "Your email", with: "pat@example.com"
    click_button "Request quotes"

    expect(page).to have_text("200 pallet of Reclaimed Victorian bricks")
  end
end
