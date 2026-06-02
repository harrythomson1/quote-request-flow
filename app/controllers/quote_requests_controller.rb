class QuoteRequestsController < ApplicationController
  def index
    @quote_requests = QuoteRequest.includes(:material, :quotes).order(created_at: :desc)
  end

  def show
    @quote_request = QuoteRequest.find(params[:id])
    @sort = Quote::SORTS.key?(params[:sort]) ? params[:sort] : "price"
    @quotes = @quote_request.quotes.includes(:supplier).ranked(by: @sort)
    @quote = @quote_request.quotes.build
  end

  def new
    @quote_request = QuoteRequest.new
  end

  def create
    @quote_request = QuoteRequest.new(quote_request_params)

    if @quote_request.save
      redirect_to @quote_request, notice: "Quote request submitted — suppliers can now respond."
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def quote_request_params
    attrs = params.expect(quote_request: [ :material_id, :other_material_name, :other_material_unit, :quantity, :delivery_postcode, :customer_name, :customer_email, :notes ])
    # "other" is the dropdown's off-catalogue sentinel, not a real material id.
    attrs[:material_id] = nil if attrs[:material_id] == "other"
    attrs
  end
end
