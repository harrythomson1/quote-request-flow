class Material < ApplicationRecord
  has_many :quote_requests, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :unit, presence: true

  # Used in selects, e.g. "Ready-mix concrete (m³)".
  def label
    "#{name} (#{unit})"
  end
end
