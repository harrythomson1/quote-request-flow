class Supplier < ApplicationRecord
  has_many :quotes, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { case_sensitive: false }
end
