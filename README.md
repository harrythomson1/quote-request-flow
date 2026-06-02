# Materials Market — Quote Flow

A small Rails app modelling quote requests for heavy building materials:

1. A **customer** requests a quote for a single material (quantity, delivery postcode, contact details).
2. **Suppliers** respond with a unit price and a lead time.
3. The app **surfaces the options clearly** and lets the customer decide what "best" means — cheapest or fastest delivery — re-ranking live.

## Domain model

| Model          | Key fields                                                                   | Notes                                           |
| -------------- | ---------------------------------------------------------------------------- | ----------------------------------------------- |
| `Material`     | name, unit                                                                   | Seeded catalogue (e.g. Ready-mix concrete / m³) |
| `Supplier`     | name                                                                         | Seeded; a quote references one or names its own |
| `QuoteRequest` | material *(optional)*, other_material_name/unit, quantity, delivery_postcode, customer_name, customer_email, notes | A catalogue material **or** a free-text one |
| `Quote`        | quote_request, supplier *(optional)*, other_supplier_name, price_pence, lead_time_days | A listed **or** free-text supplier's response |

- A request `has_many :quotes`; a quote belongs to a request and (optionally) a listed supplier.
- Money is stored as integer pence via **money-rails** and exposed as a GBP `Money` (`price`); `Quote#total` is `price × quantity`.
- `Quote.ranked(by:)` is the single source of truth for ordering — `"price"` or `"lead_time"`, each with a deterministic tie-breaker.

## Key decisions & trade-offs

- **No auth (per brief):** anyone can submit a request, and anyone can respond as a supplier picked from a dropdown. The request index doubles as the suppliers' worklist.
- **Off-catalogue requests:** if a material isn't listed, the customer picks **"Other (not listed)"** in the dropdown and types a name + unit, stored on the request itself (`material` becomes optional). Public input never mutates the curated catalogue. A single dropdown is mutually exclusive by construction (no half-and-half state); a Stimulus controller reveals the free-text fields when "Other" is chosen, and the sentinel is scrubbed server-side so it never lands in `material_id`. With no JS the fields are just visible and the server validation is the guard. The identical pattern lets a quote name an unlisted **supplier** — one shared `other-option` Stimulus controller drives both dropdowns.
- **money-rails over a plain decimal:** money is the one thing worth not hand-rolling — it's integer pence under the hood (correct) and gives `£` formatting for free. The cost is one dependency on a single-currency app.
- **Customer-defined "best":** rather than hard-coding "cheapest", the customer toggles Cheapest ↔ Fastest. `lead_time_days` is required so both orderings are total. Quantity lives on the request, so ranking by unit price is equivalent to ranking by total cost.
- **Hotwire = one Turbo Frame:** the toggle re-renders just the quotes frame server-side (`turbo_action: advance` keeps the URL shareable). Ranking stays in Ruby — testable, with no duplicated sort logic in JS.
- **Postcode:** presence + normalisation (upcase/strip); deliberately no strict UK regex (brittle, and rejects valid edge cases).
- **One quote per supplier per request:** model validation backed by a composite unique index.

## Deliberately left out (time-boxed)

- **Accept / negotiate / order** — the flow stops at surfacing the best option.
- **Live broadcast of new quotes** — submitting a quote is a normal redirect. With more time it would be a Turbo Stream broadcast over Solid Cable, so every viewer updates in real time.
- **Itemised delivery cost** — the quoted price is treated as all-in delivered.
- **Request lifecycle/status** — a request is always open.

## Running it

```bash
bundle install
bin/rails db:prepare   # create + migrate
bin/rails db:seed      # materials, suppliers, and a demo request
bin/rails server       # http://localhost:3000
```

## Tests

```bash
bundle exec rspec              # all specs (models, requests, system)
bundle exec rspec spec/models  # just the model layer
```

- **Model specs** carry the weight: validations, `ranked` ordering + tie-breaks, and `total`.
- **Request specs** cover the create/show flows (valid + invalid input).
- **One system spec** drives headless Chrome to prove the toggle re-ranks without a full page reload.
