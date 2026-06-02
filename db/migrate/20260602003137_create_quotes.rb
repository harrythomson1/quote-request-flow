class CreateQuotes < ActiveRecord::Migration[8.1]
  def change
    create_table :quotes do |t|
      t.references :quote_request, null: false, foreign_key: true
      t.references :supplier, null: false, foreign_key: true
      t.integer :price_pence, null: false
      t.integer :lead_time_days, null: false

      t.timestamps
    end

    # One quote per supplier per request (backs the model validation).
    add_index :quotes, [ :quote_request_id, :supplier_id ], unique: true
  end
end
