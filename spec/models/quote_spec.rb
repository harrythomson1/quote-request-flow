require "rails_helper"

RSpec.describe Quote, type: :model do
  it "has a valid factory" do
    expect(build(:quote)).to be_valid
  end

  describe "validations" do
    it "requires a price greater than zero" do
      aggregate_failures do
        expect(build(:quote, price_pence: 0)).not_to be_valid
        expect(build(:quote, price_pence: -100)).not_to be_valid
      end
    end

    it "requires a non-negative, whole lead time" do
      aggregate_failures do
        expect(build(:quote, lead_time_days: nil)).not_to be_valid
        expect(build(:quote, lead_time_days: -1)).not_to be_valid
        expect(build(:quote, lead_time_days: 0)).to be_valid
      end
    end

    it "allows only one quote per supplier on a given request" do
      request = create(:quote_request)
      supplier = create(:supplier)
      create(:quote, quote_request: request, supplier: supplier)

      expect(build(:quote, quote_request: request, supplier: supplier)).not_to be_valid
    end

    it "lets the same supplier quote on different requests" do
      supplier = create(:supplier)
      create(:quote, supplier: supplier)

      expect(build(:quote, supplier: supplier)).to be_valid
    end
  end

  describe "supplier source" do
    it "is valid with a free-text supplier instead of a listed one" do
      expect(build(:quote, :other_supplier)).to be_valid
    end

    it "is invalid with neither a listed nor a free-text supplier" do
      expect(build(:quote, supplier: nil)).not_to be_valid
    end

    it "drops the free-text name when a listed supplier is chosen" do
      quote = create(:quote, other_supplier_name: "Ignored")

      aggregate_failures do
        expect(quote.other_supplier_name).to be_nil
        expect(quote.supplier_name).to eq(quote.supplier.name)
      end
    end

    it "exposes the supplier name through a helper regardless of source" do
      expect(build(:quote, :other_supplier).supplier_name).to eq("Independent Aggregates Ltd")
    end

    it "allows several off-catalogue suppliers on one request" do
      request = create(:quote_request)
      create(:quote, :other_supplier, quote_request: request, other_supplier_name: "Acme")

      expect(build(:quote, :other_supplier, quote_request: request, other_supplier_name: "Bravo")).to be_valid
    end
  end

  describe "#total" do
    it "multiplies the unit price by the requested quantity" do
      request = create(:quote_request, quantity: 4)
      quote = build(:quote, quote_request: request, price_pence: 2_50)

      expect(quote.total).to eq(Money.new(10_00, "GBP"))
    end
  end

  describe ".ranked" do
    let(:request) { create(:quote_request) }
    let!(:mid)   { create(:quote, quote_request: request, price_pence: 20_00, lead_time_days: 3) }
    let!(:cheap) { create(:quote, quote_request: request, price_pence: 10_00, lead_time_days: 10) }
    let!(:fast)  { create(:quote, quote_request: request, price_pence: 30_00, lead_time_days: 1) }

    it "orders by price (cheapest first) by default" do
      expect(request.quotes.ranked).to eq([ cheap, mid, fast ])
    end

    it "orders by lead time (fastest first) when asked" do
      expect(request.quotes.ranked(by: "lead_time")).to eq([ fast, mid, cheap ])
    end

    it "falls back to price ordering for an unknown sort key" do
      expect(request.quotes.ranked(by: "bogus")).to eq([ cheap, mid, fast ])
    end

    it "breaks ties with the secondary key" do
      tie = create(:quote, quote_request: request, price_pence: 10_00, lead_time_days: 2)

      # Two quotes at £10.00: the faster one (tie) sorts ahead of cheap.
      expect(request.quotes.ranked(by: "price").first(2)).to eq([ tie, cheap ])
    end
  end
end
