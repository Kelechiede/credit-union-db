-- Composite index matching the month-end query: filter by account, then range on time
CREATE INDEX IF NOT EXISTS idx_txn_account_ts
    ON cu.transactions (account_id, txn_ts);
ANALYZE cu.transactions;