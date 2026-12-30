# FUNDORA Database

SQLite schema, migrations, and seed data for the FUNDORA C++ backend.

## Structure
- `schema.sql` — Core tables (`users`, `campaigns`, `contributions`) and indexes.
- `seed.sql` — Idempotent sample data for local development.
- `migrations/` — Versioned SQL migration scripts.

## Local Initialization
```powershell
sqlite3 database/fundora.db ".read database/schema.sql"
sqlite3 database/fundora.db ".read database/seed.sql"
```

The C++ backend (`backend/`) also automatically applies `schema.sql` on startup when initializing the database.
