-- FUNDORA Sample Seed Data (idempotent)
PRAGMA foreign_keys = ON;

INSERT OR IGNORE INTO users (id, full_name, email, phone, password_hash) VALUES
    (1, 'Aarav Mehta', 'aarav@fundora.local', '+919876543211', ''),
    (2, 'Maya Lin', 'maya@fundora.local', '+919876543212', ''),
    (3, 'Noah Brooks', 'noah@fundora.local', '+919876543213', '');

INSERT OR IGNORE INTO campaigns (id, owner_id, title, description, goal_amount_cents, raised_amount_cents, currency, status) VALUES
    (1, 1, 'Clean Water Initiative', 'Portable filtration kits for rural schools.', 500000, 175000, 'USD', 'active'),
    (2, 2, 'Community Coding Lab', 'Refurbished laptops and weekend workshops.', 300000, 300000, 'USD', 'funded'),
    (3, 3, 'Solar Study Lamps', 'Rechargeable lamps for off-grid students.', 200000, 45000, 'USD', 'active');

INSERT OR IGNORE INTO contributions (id, campaign_id, contributor_id, amount_cents, note) VALUES
    (1, 1, 2, 100000, 'Happy to support clean water access.'),
    (2, 1, 3, 75000, 'Keep up the great work!'),
    (3, 2, 1, 300000, 'Full sponsorship for the lab.'),
    (4, 3, 2, 45000, 'First milestone boost.');
