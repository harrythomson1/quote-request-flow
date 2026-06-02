class AddOtherSupplierToQuotes < ActiveRecord::Migration[8.1]
  def change
    add_column :quotes, :other_supplier_name, :string

    # A quote now references a listed supplier OR carries a free-text one.
    change_column_null :quotes, :supplier_id, true
  end
end
