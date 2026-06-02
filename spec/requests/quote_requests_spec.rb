require "rails_helper"

RSpec.describe "QuoteRequests", type: :request do
  describe "GET /quote_requests" do
    it "lists existing requests" do
      request = create(:quote_request)

      get quote_requests_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(request.material.name)
    end
  end

  describe "GET /quote_requests/new" do
    it "renders the request form" do
      get new_quote_request_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /quote_requests" do
    let(:material) { create(:material) }

    it "creates a request and redirects to it" do
      expect {
        post quote_requests_path, params: {
          quote_request: {
            material_id: material.id, quantity: 5, delivery_postcode: "ec1a 1bb",
            customer_name: "Jo", customer_email: "jo@example.com"
          }
        }
      }.to change(QuoteRequest, :count).by(1)

      expect(response).to redirect_to(QuoteRequest.last)
    end

    it "re-renders the form with errors on invalid input" do
      expect {
        post quote_requests_path, params: {
          quote_request: { material_id: material.id, quantity: 0, customer_email: "bad" }
        }
      }.not_to change(QuoteRequest, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "creates an off-catalogue request from the free-text fields" do
      expect {
        post quote_requests_path, params: {
          quote_request: {
            quantity: 3, delivery_postcode: "ls1 1aa", customer_name: "Jo",
            customer_email: "jo@example.com",
            other_material_name: "Reclaimed oak beams", other_material_unit: "each"
          }
        }
      }.to change(QuoteRequest, :count).by(1)

      expect(QuoteRequest.last.material_name).to eq("Reclaimed oak beams")
    end

    it "treats the dropdown's 'other' sentinel as an off-catalogue request" do
      expect {
        post quote_requests_path, params: {
          quote_request: {
            material_id: "other", quantity: 3, delivery_postcode: "ls1 1aa",
            customer_name: "Jo", customer_email: "jo@example.com",
            other_material_name: "Reclaimed oak beams", other_material_unit: "each"
          }
        }
      }.to change(QuoteRequest, :count).by(1)

      request = QuoteRequest.last
      aggregate_failures do
        expect(request.material).to be_nil
        expect(request.material_name).to eq("Reclaimed oak beams")
      end
    end
  end

  describe "GET /quote_requests/:id" do
    it "shows the request details" do
      request = create(:quote_request)

      get quote_request_path(request)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(request.delivery_postcode)
    end
  end
end
