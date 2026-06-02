# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Start the dev server
bin/rails server

# Run all specs (model, request, and system)
bundle exec rspec

# Run a single spec file
bundle exec rspec spec/models/your_model_spec.rb

# Run a single spec by line number
bundle exec rspec spec/models/your_model_spec.rb:42

# Lint
bundle exec rubocop

# Auto-fix lint issues
bundle exec rubocop -a

# Security scan
bundle exec brakeman
bundle exec bundler-audit check --update

# Database
bin/rails db:create db:migrate db:seed
bin/rails db:migrate          # run pending migrations
bin/rails db:rollback         # roll back the last migration
```

## Architecture

**Stack:** Ruby 3.4.9 · Rails 8.1 · SQLite3 · Hotwire (Turbo + Stimulus) · Propshaft · Importmap

**Module name:** `QuoteRequestFlow` (defined in `config/application.rb`)

**Background jobs / cache / websockets** are all database-backed via Solid Queue, Solid Cache, and Solid Cable — no Redis required. In production these use separate SQLite databases (`storage/production_queue.sqlite3`, `_cache.sqlite3`, `_cable.sqlite3`).

**JavaScript** is delivered via importmap (no bundler/Node build step). Stimulus controllers live in `app/javascript/controllers/`.

**Styling/assets** use Propshaft (a simpler asset pipeline than Sprockets — no asset fingerprinting helpers needed beyond `asset_path`).

**Deployment** is via Kamal (`config/deploy.yml`). The app runs as a Docker container.

**Linting:** RuboCop with the `rubocop-rails-omakase` style guide (no custom overrides beyond the defaults).

**Testing:** RSpec (`rspec-rails`) with `factory_bot` for test data; Capybara + Selenium (headless Chrome) for system specs. The brief specified RSpec, so the default Minitest `test/` directory was removed in favour of `spec/`.
