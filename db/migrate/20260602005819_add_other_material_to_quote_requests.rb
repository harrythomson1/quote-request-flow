class AddOtherMaterialToQuoteRequests < ActiveRecord::Migration[8.1]
  def change
    add_column :quote_requests, :other_material_name, :string
    add_column :quote_requests, :other_material_unit, :string

    # A request now references a catalogue material OR carries a free-text one.
    change_column_null :quote_requests, :material_id, true
  end
end
