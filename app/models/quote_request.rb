class QuoteRequest < ApplicationRecord
  belongs_to :material, optional: true
  has_many :quotes, dependent: :destroy

  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :delivery_postcode, presence: true
  validates :customer_name, presence: true
  validates :customer_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  # The material is either picked from the catalogue or described free-hand for
  # something we don't stock. A catalogue choice wins; otherwise we need a name
  # and a unit so the quantity still reads sensibly.
  before_validation :drop_other_material, if: -> { material.present? }
  validate :material_specified
  validates :other_material_unit, presence: true, if: -> { other_material_name.present? }

  # Tidy user input rather than reject it: a postcode is the same whatever the
  # spacing/case, and emails are case-insensitive. Deliberately no strict UK
  # postcode regex — that's brittle and rejects valid edge cases.
  normalizes :delivery_postcode, with: ->(value) { value.strip.upcase }
  normalizes :customer_email, with: ->(value) { value.strip.downcase }
  normalizes :other_material_name, with: ->(value) { value.strip }
  normalizes :other_material_unit, with: ->(value) { value.strip }

  # Display helpers, so views don't care whether the material is from the
  # catalogue or free text.
  def material_name
    material&.name || other_material_name
  end

  def material_unit
    material&.unit || other_material_unit
  end

  private

  def drop_other_material
    self.other_material_name = nil
    self.other_material_unit = nil
  end

  def material_specified
    return if material.present? || other_material_name.present?

    errors.add(:base, "Choose a material from the list, or describe one that isn't listed")
  end
end
