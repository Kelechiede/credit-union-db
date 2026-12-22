# credit-union-db

A PostgreSQL database for a small credit union: normalised schema, realistic volume, query tuning, and (in progress) stored procedures, an audit trail, row-level security and a tested backup-and-restore drill.

**Scenario:** the credit union's month-end statements are slow, there is no audit trail, and nobody has tested a restore. This project fixes each problem and records the evidence.

## Results: month-end statement query

A month-end statement query (one account, one month) on **5,000,000 transactions**.

| | Before | After |
|---|---|---|
| Query plan | Parallel Seq Scan (reads the whole table) | Index Scan on `(account_id, txn_ts)` |
| Execution time (warm cache) | 113–206 ms | **0.08–0.10 ms** |
| Data pages read | ~46,750 | **18** |

**~1,500× faster**, with the same 12 rows returned. The composite index took 3.9 s to build.

- Before plan: [`docs/explain_before.txt`](docs/explain_before.txt)
- After plan: [`docs/explain_after.txt`](docs/explain_after.txt)
- Index: [`sql/tuning/04_add_index.sql`](sql/tuning/04_add_index.sql)

**Why it works:** the index is ordered by account first, then time, so PostgreSQL jumps straight to one account's rows for the month, already sorted by `txn_ts`. That removes both the full scan and the sort.

*Measured with `EXPLAIN (ANALYZE, BUFFERS)` on PostgreSQL 16 in Docker, on a laptop VM. Times vary by run; page counts are the stable comparison.*

## Schema (3NF)

![ERD](docs/images/erd.png)

`branches` → `members` → `accounts` → `transactions`. Money is `numeric(12,2)`, never float, and CHECK constraints stop negative balances and invalid account and transaction types.

## Data volume

| Table | Rows |
|---|---|
| branches | 5 |
| members | 50,000 |
| accounts | 75,000 |
| transactions | 5,000,000 (472 MB) |

The seed is generated with `generate_series` and loads in about 48 seconds.

## How to run

Requires Docker.

```bash
docker compose up -d
docker exec -i creditunion-db psql -U de -d creditunion < sql/schema/01_tables.sql
docker exec -i creditunion-db psql -U de -d creditunion -v ON_ERROR_STOP=1 < sql/seed/02_seed.sql
docker exec -i creditunion-db psql -U de -d creditunion < sql/tuning/03_month_end_before.sql
docker exec -i creditunion-db psql -U de -d creditunion < sql/tuning/04_add_index.sql
docker exec -i creditunion-db psql -U de -d creditunion < sql/tuning/05_month_end_after.sql
```

The database listens on `localhost:5433`, user and password `de` (local demo credentials only).

## Roadmap

- [x] Normalised schema and ERD
- [x] 5 million row seed
- [x] Query tuning with before/after evidence
- [ ] `transfer_funds` stored procedure with row locking and overdraft check
- [ ] Audit trail trigger (JSONB before/after)
- [ ] Roles, least privilege and row-level security by branch
- [ ] Scripted backup and restore drill
- [ ] Monthly partitioning of `transactions`

## Tools

PostgreSQL 16 · Docker Compose · SQL · DBeaver · Git