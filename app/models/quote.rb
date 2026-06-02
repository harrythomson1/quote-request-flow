class Quote < ApplicationRecord
  belongs_to :quote_request
  belongs_to :supplier

  # Stored as integer pence (price_pence); `price` is a GBP Money object.
  monetize :price_pence, as: "price", numericality: { greater_than: 0 }

  # The ways a customer can rank quotes. Each ordering carries a tie-breaker so
  # the result is deterministic. Quantity is fixed per request, so ranking by
  # unit price is equivalent to ranking by total cost.
  SORTS = {
    "price"     => %i[price_pence lead_time_days],
    "lead_time" => %i[lead_time_days price_pence]
  }.freeze

  scope :ranked, ->(by: "price") { order(*SORTS.fetch(by.to_s, SORTS.fetch("price"))) }

  validates :lead_time_days, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :supplier_id, uniqueness: {
    scope: :quote_request_id, message: "has already quoted on this request"
  }

  # Total cost for the requested quantity, as a Money.
  def total
    price * quote_request.quantity
  end
end
