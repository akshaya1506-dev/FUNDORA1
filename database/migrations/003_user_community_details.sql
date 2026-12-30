-- Migration 003: Add community details columns to users table
PRAGMA foreign_keys = ON;

ALTER TABLE users ADD COLUMN community_name TEXT NOT NULL DEFAULT '';
ALTER TABLE users ADD COLUMN community_role TEXT NOT NULL DEFAULT 'member';
ALTER TABLE users ADD COLUMN city TEXT NOT NULL DEFAULT '';

INSERT OR IGNORE INTO schema_migrations (version, name) VALUES (3, '003_user_community_details');
