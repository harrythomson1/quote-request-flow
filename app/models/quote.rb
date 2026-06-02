class Quote < ApplicationRecord
  belongs_to :quote_request
  belongs_to :supplier, optional: true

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

  # A quote names a supplier, either from the seeded list or free-text for one
  # we don't have on file. A listed supplier wins; otherwise a name is required.
  before_validation :drop_other_supplier, if: -> { supplier.present? }
  validate :supplier_specified

  # One quote per *listed* supplier per request. allow_nil skips the rule for
  # off-catalogue quotes (no supplier_id), so several are allowed on a request.
  validates :supplier_id, uniqueness: {
    scope: :quote_request_id, allow_nil: true, message: "has already quoted on this request"
  }

  normalizes :other_supplier_name, with: ->(value) { value.strip }

  # Total cost for the requested quantity, as a Money.
  def total
    price * quote_request.quantity
  end

  # The supplier's name, whether listed or free text.
  def supplier_name
    supplier&.name || other_supplier_name
  end

  private

  def drop_other_supplier
    self.other_supplier_name = nil
  end

  def supplier_specified
    return if supplier.present? || other_supplier_name.present?

    errors.add(:base, "Choose a supplier from the list, or name one that isn't listed")
  end
end
