-- Realistic volume so performance problems actually show.
BEGIN;

INSERT INTO cu.branches (name, city) VALUES
  ('Downtown', 'St. John''s'),
  ('Mount Pearl', 'Mount Pearl'),
  ('Paradise', 'Paradise'),
  ('Corner Brook', 'Corner Brook'),
  ('Gander', 'Gander');

-- 50,000 members spread across the 5 branches
INSERT INTO cu.members (branch_id, first_name, last_name, email, joined_on)
SELECT 1 + (g % 5),
       'First' || g,
       'Last' || g,
       'member' || g || '@example.com',
       date '2015-01-01' + (g % 3650)
FROM generate_series(1, 50000) AS g;

-- Every member has chequing; every second member also has savings (75,000 accounts)
INSERT INTO cu.accounts (member_id, account_type, balance, opened_at)
SELECT m.member_id, t.account_type,
       round((random() * 20000)::numeric, 2),
       m.joined_on::timestamptz
FROM cu.members m
CROSS JOIN (VALUES ('chequing'), ('savings')) AS t(account_type)
WHERE t.account_type = 'chequing' OR m.member_id % 2 = 0;

-- 5,000,000 transactions over 2025-2026
INSERT INTO cu.transactions (account_id, txn_ts, txn_type, amount, description)
SELECT 1 + floor(random() * a.max_id)::bigint,
       timestamptz '2025-01-01' + random() * interval '730 days',
       (ARRAY['deposit','withdrawal','transfer_in','transfer_out','fee'])[1 + floor(random() * 5)::int],
       round((1 + random() * 999)::numeric, 2),
       'seed'
FROM generate_series(1, 5000000) AS g,
     (SELECT max(account_id) AS max_id FROM cu.accounts) AS a;

COMMIT;

ANALYZE;