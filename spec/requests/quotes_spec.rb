require "rails_helper"

RSpec.describe "Quotes", type: :request do
  let(:quote_request) { create(:quote_request) }
  let(:supplier) { create(:supplier) }

  describe "POST /quote_requests/:id/quotes" do
    it "adds a quote and redirects back to the request" do
      expect {
        post quote_request_quotes_path(quote_request), params: {
          quote: { supplier_id: supplier.id, price: "12.50", lead_time_days: 4 }
        }
      }.to change { quote_request.quotes.count }.by(1)

      expect(response).to redirect_to(quote_request_path(quote_request))
      expect(quote_request.quotes.last.price).to eq(Money.new(12_50, "GBP"))
    end

    it "re-renders the request with errors on invalid input" do
      post quote_request_quotes_path(quote_request), params: {
        quote: { supplier_id: supplier.id, price: "0", lead_time_days: -1 }
      }

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "accepts an off-catalogue supplier via the 'other' sentinel" do
      expect {
        post quote_request_quotes_path(quote_request), params: {
          quote: { supplier_id: "other", other_supplier_name: "Independent Aggregates Ltd",
                   price: "30.00", lead_time_days: 6 }
        }
      }.to change { quote_request.quotes.count }.by(1)

      quote = quote_request.quotes.last
      aggregate_failures do
        expect(quote.supplier).to be_nil
        expect(quote.supplier_name).to eq("Independent Aggregates Ltd")
      end
    end
  end

  describe "the request page with quotes" do
    it "renders each supplier's quote and flags the best one" do
      create(:quote, quote_request: quote_request, supplier: create(:supplier, name: "Cheap Co"), price_pence: 10_00)
      create(:quote, quote_request: quote_request, supplier: create(:supplier, name: "Pricey Co"), price_pence: 50_00)

      get quote_request_path(quote_request)

      aggregate_failures do
        expect(response.body).to include("Cheap Co", "Pricey Co")
        expect(response.body).to include("Cheapest")
      end
    end

    it "labels the best option by lead time when sorted that way" do
      create(:quote, quote_request: quote_request, supplier: supplier, price_pence: 10_00, lead_time_days: 9)
      create(:quote, quote_request: quote_request, supplier: create(:supplier, name: "Fast Co"), price_pence: 90_00, lead_time_days: 1)

      get quote_request_path(quote_request, sort: "lead_time")

      expect(response.body).to include("Fastest")
    end

    it "renders the quotes table for an off-catalogue request" do
      request = create(:quote_request, :off_catalogue)
      create(:quote, quote_request: request, supplier: create(:supplier, name: "Cheap Co"), price_pence: 10_00)

      get quote_request_path(request)

      aggregate_failures do
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Reclaimed Victorian bricks", "pallet")
      end
    end
  end
end
