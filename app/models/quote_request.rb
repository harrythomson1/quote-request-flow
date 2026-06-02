class QuoteRequest < ApplicationRecord
  belongs_to :material
  has_many :quotes, dependent: :destroy

  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :delivery_postcode, presence: true
  validates :customer_name, presence: true
  validates :customer_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  # Tidy user input rather than reject it: a postcode is the same whatever the
  # spacing/case, and emails are case-insensitive. Deliberately no strict UK
  # postcode regex — that's brittle and rejects valid edge cases.
  normalizes :delivery_postcode, with: ->(value) { value.strip.upcase }
  normalizes :customer_email, with: ->(value) { value.strip.downcase }
end
