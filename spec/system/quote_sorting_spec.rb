require "rails_helper"

RSpec.describe "Sorting supplier quotes", type: :system do
  it "re-ranks between cheapest and fastest without a full page reload" do
    request = create(:quote_request)
    create(:quote, quote_request: request, supplier: create(:supplier, name: "Budget Builders"), price_pence: 10_00, lead_time_days: 14)
    create(:quote, quote_request: request, supplier: create(:supplier, name: "Rapid Supplies"), price_pence: 80_00, lead_time_days: 1)

    visit quote_request_path(request)

    # Default sort: cheapest first, flagged as the best option.
    expect(page).to have_css("tbody tr:first-child", text: "Budget Builders")
    expect(page).to have_css("tr.is-best", text: "Budget Builders")

    # Tag the live document so we can prove the toggle swaps the frame in place
    # rather than triggering a full page reload.
    page.execute_script("window.__noReload = true")

    click_link "Fastest delivery"

    # Toggling re-ranks the frame: fastest is now first and flagged best...
    expect(page).to have_css("tbody tr:first-child", text: "Rapid Supplies")
    expect(page).to have_css("tr.is-best", text: "Rapid Supplies")

    # ...and the document was never fully reloaded.
    expect(page.evaluate_script("window.__noReload")).to be(true)
  end
end
