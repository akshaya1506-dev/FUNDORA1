-- Migration 002: Add phone and password_hash columns for authentication
PRAGMA foreign_keys = ON;

ALTER TABLE users ADD COLUMN phone TEXT;
ALTER TABLE users ADD COLUMN password_hash TEXT NOT NULL DEFAULT '';

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_phone ON users(phone) WHERE phone IS NOT NULL;

INSERT OR IGNORE INTO schema_migrations (version, name) VALUES (2, '002_auth_users');
