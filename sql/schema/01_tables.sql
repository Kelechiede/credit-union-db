-- Credit union core schema (3NF). Money is numeric(12,2), never float.
CREATE SCHEMA IF NOT EXISTS cu;

CREATE TABLE cu.branches (
    branch_id   smallint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        text NOT NULL UNIQUE,
    city        text NOT NULL
);

CREATE TABLE cu.members (
    member_id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    branch_id   smallint NOT NULL REFERENCES cu.branches(branch_id),
    first_name  text NOT NULL,
    last_name   text NOT NULL,
    email       text NOT NULL UNIQUE,
    joined_on   date NOT NULL DEFAULT current_date
);

CREATE TABLE cu.accounts (
    account_id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    member_id    bigint NOT NULL REFERENCES cu.members(member_id),
    account_type text NOT NULL CHECK (account_type IN ('chequing', 'savings')),
    balance      numeric(12,2) NOT NULL DEFAULT 0 CHECK (balance >= 0),
    opened_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE cu.transactions (
    txn_id      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    account_id  bigint NOT NULL REFERENCES cu.accounts(account_id),
    txn_ts      timestamptz NOT NULL,
    txn_type    text NOT NULL CHECK (txn_type IN ('deposit','withdrawal','transfer_in','transfer_out','fee')),
    amount      numeric(12,2) NOT NULL CHECK (amount > 0),
    description text
);
-- Deliberately NO index on transactions(account_id, txn_ts) yet:
-- milestone 3 measures the month-end query before and after adding it.