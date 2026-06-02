class QuotesController < ApplicationController
  def create
    @quote_request = QuoteRequest.find(params[:quote_request_id])
    @quote = @quote_request.quotes.build(quote_params)

    if @quote.save
      redirect_to quote_request_path(@quote_request, sort: params[:sort]),
                  notice: "Quote from #{@quote.supplier_name} added."
    else
      # Re-render the request page so the invalid quote's errors are shown.
      @sort = Quote::SORTS.key?(params[:sort]) ? params[:sort] : "price"
      @quotes = @quote_request.quotes.includes(:supplier).ranked(by: @sort)
      render "quote_requests/show", status: :unprocessable_content
    end
  end

  private

  def quote_params
    attrs = params.expect(quote: [ :supplier_id, :other_supplier_name, :price, :lead_time_days ])
    # "other" is the dropdown's off-catalogue sentinel, not a real supplier id.
    attrs[:supplier_id] = nil if attrs[:supplier_id] == "other"
    attrs
  end
end
