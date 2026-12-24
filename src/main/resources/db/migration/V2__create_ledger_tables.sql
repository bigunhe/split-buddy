CREATE TABLE transactions (
                              id           UUID         PRIMARY KEY,
                              group_id     UUID         NOT NULL REFERENCES expense_groups (id),
                              type         VARCHAR(10)  NOT NULL CHECK (type IN ('EXPENSE', 'SETTLEMENT', 'REVERSAL')),
                              description  VARCHAR(120) NOT NULL CHECK (length(trim(description)) > 0),
                              created_by   UUID         NOT NULL REFERENCES members (id),
                              request_hash BYTEA        NOT NULL CHECK (octet_length(request_hash) = 32),
                              reverses_id  UUID         UNIQUE REFERENCES transactions (id),
                              created_at   TIMESTAMPTZ  NOT NULL DEFAULT now(),
                              CHECK ((type = 'REVERSAL') = (reverses_id IS NOT NULL))
);
CREATE INDEX idx_transactions_group_created ON transactions (group_id, created_at);

CREATE TABLE entries (
                         id             BIGINT      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                         transaction_id UUID        NOT NULL REFERENCES transactions (id),
                         member_id      UUID        NOT NULL REFERENCES members (id),
                         kind           VARCHAR(10) NOT NULL CHECK (kind IN ('PAID', 'CONSUMED', 'SETTLEMENT')),
                         amount         BIGINT      NOT NULL CHECK (amount <> 0),
                         created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_entries_transaction ON entries (transaction_id);
CREATE INDEX idx_entries_member      ON entries (member_id);