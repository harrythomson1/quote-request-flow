class CreateQuoteRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :quote_requests do |t|
      t.references :material, null: false, foreign_key: true
      t.integer :quantity, null: false
      t.string :delivery_postcode, null: false
      t.string :customer_name, null: false
      t.string :customer_email, null: false
      t.text :notes

      t.timestamps
    end
  end
end
