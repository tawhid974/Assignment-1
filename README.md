# E-commerce Database

This folder contains a PostgreSQL schema for an e-commerce application.

## Files
- `db/000_extensions.sql` – enable helpful PostgreSQL extensions
- `db/010_enums.sql` – enumerated types
- `db/020_core.sql` – core tables (customers, addresses, products, variants, carts, orders)
- `db/030_supporting.sql` – supporting tables (reviews, coupons, discounts, payments, shipments)
- `db/040_indexes.sql` – additional indexes
- `db/050_triggers.sql` – totals calculation and triggers
- `db/060_seed.sql` – seed data
- `db/999_aggregate.sql` – aggregator script to run all above

## Usage
Run from within the `db` directory using `psql` connected to your target database:

```bash
cd db
psql "$DATABASE_URL" -f 999_aggregate.sql
```

Or with a local database:

```bash
createdb shop_dev || true
psql shop_dev -f 999_aggregate.sql
```
