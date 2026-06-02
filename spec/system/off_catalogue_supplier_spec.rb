require "rails_helper"

RSpec.describe "Quoting as an unlisted supplier", type: :system do
  it "reveals the free-text supplier field when 'Other' is chosen and saves the quote" do
    request = create(:quote_request)

    visit quote_request_path(request)

    # The free-text supplier field stays hidden until "Other" is chosen.
    expect(page).to have_no_field("Supplier name")

    select "Other (not listed)", from: "Supplier"

    fill_in "Supplier name", with: "Independent Aggregates Ltd"
    fill_in "Unit price (£)", with: "30.00"
    fill_in "Lead time (days)", with: "6"
    click_button "Submit quote"

    expect(page).to have_text("Independent Aggregates Ltd")
  end
end
