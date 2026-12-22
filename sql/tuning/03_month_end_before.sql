-- Month-end statement for one account: November 2026
EXPLAIN (ANALYZE, BUFFERS)
SELECT txn_ts, txn_type, amount
FROM cu.transactions
WHERE account_id = 69146
  AND txn_ts >= '2026-11-01'
  AND txn_ts <  '2026-12-01'
ORDER BY txn_ts;