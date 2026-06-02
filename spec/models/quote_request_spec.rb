require "rails_helper"

RSpec.describe QuoteRequest, type: :model do
  it "has a valid factory" do
    expect(build(:quote_request)).to be_valid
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

  describe "material source" do
    it "is valid with a catalogue material" do
      expect(build(:quote_request)).to be_valid
    end

    it "is valid with a free-text material instead" do
      expect(build(:quote_request, :off_catalogue)).to be_valid
    end

    it "is invalid with neither a catalogue nor a free-text material" do
      expect(build(:quote_request, material: nil)).not_to be_valid
    end

    it "requires a unit when the material is free text" do
      expect(build(:quote_request, :off_catalogue, other_material_unit: "")).not_to be_valid
    end

    it "drops free-text fields when a catalogue material is chosen" do
      request = create(:quote_request, other_material_name: "Ignored", other_material_unit: "box")

      aggregate_failures do
        expect(request.other_material_name).to be_nil
        expect(request.material_name).to eq(request.material.name)
      end
    end

    it "exposes name and unit through display helpers regardless of source" do
      request = build(:quote_request, :off_catalogue)

      aggregate_failures do
        expect(request.material_name).to eq("Reclaimed Victorian bricks")
        expect(request.material_unit).to eq("pallet")
      end
    end
  end
end
