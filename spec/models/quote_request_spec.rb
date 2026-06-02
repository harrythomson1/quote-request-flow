require "rails_helper"

RSpec.describe QuoteRequest, type: :model do
  it "has a valid factory" do
    expect(build(:quote_request)).to be_valid
  end

  it "requires a material" do
    expect(build(:quote_request, material: nil)).not_to be_valid
  end

  it "requires a positive, whole quantity" do
    aggregate_failures do
      expect(build(:quote_request, quantity: nil)).not_to be_valid
      expect(build(:quote_request, quantity: 0)).not_to be_valid
      expect(build(:quote_request, quantity: -5)).not_to be_valid
      expect(build(:quote_request, quantity: 2.5)).not_to be_valid
    end
  end

  it "requires a name and a delivery postcode" do
    aggregate_failures do
      expect(build(:quote_request, customer_name: "")).not_to be_valid
      expect(build(:quote_request, delivery_postcode: "")).not_to be_valid
    end
  end

  it "requires a well-formed email" do
    expect(build(:quote_request, customer_email: "not-an-email")).not_to be_valid
  end

  it "normalizes the postcode and email on save" do
    request = create(:quote_request, delivery_postcode: " sw1a 1aa ", customer_email: " Alex@Example.com ")

    aggregate_failures do
      expect(request.delivery_postcode).to eq("SW1A 1AA")
      expect(request.customer_email).to eq("alex@example.com")
    end
  end
end
