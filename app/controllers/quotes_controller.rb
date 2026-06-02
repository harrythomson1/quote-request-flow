class QuotesController < ApplicationController
  def create
    @quote_request = QuoteRequest.find(params[:quote_request_id])
    @quote = @quote_request.quotes.build(quote_params)

    if @quote.save
      redirect_to quote_request_path(@quote_request, sort: params[:sort]),
                  notice: "Quote from #{@quote.supplier.name} added."
    else
      # Re-render the request page so the invalid quote's errors are shown.
      @sort = Quote::SORTS.key?(params[:sort]) ? params[:sort] : "price"
      @quotes = @quote_request.quotes.includes(:supplier).ranked(by: @sort)
      render "quote_requests/show", status: :unprocessable_content
    end
  end

  private

  def quote_params
    params.expect(quote: [ :supplier_id, :price, :lead_time_days ])
  end
end
