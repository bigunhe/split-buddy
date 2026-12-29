CREATE TABLE settlement_requests (
                                     id             UUID        PRIMARY KEY,
                                     group_id       UUID        NOT NULL REFERENCES expense_groups (id),
                                     from_member_id UUID        NOT NULL REFERENCES members (id),
                                     to_member_id   UUID        NOT NULL REFERENCES members (id),
                                     amount         BIGINT      NOT NULL CHECK (amount > 0),
                                     created_by     UUID        NOT NULL REFERENCES members (id),
                                     status         VARCHAR(10) NOT NULL DEFAULT 'PENDING'
                                         CHECK (status IN ('PENDING', 'CONFIRMED', 'REJECTED')),
                                     decided_by     UUID        REFERENCES members (id),
                                     decided_at     TIMESTAMPTZ,
                                     transaction_id UUID        UNIQUE REFERENCES transactions (id),
                                     created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
                                     CHECK (from_member_id <> to_member_id),
                                     CHECK ((status = 'PENDING') = (decided_by IS NULL AND decided_at IS NULL)),
                                     CHECK (decided_by IS NULL OR decided_by = to_member_id),
                                     CHECK ((status = 'CONFIRMED') = (transaction_id IS NOT NULL))
);
CREATE INDEX idx_settlement_requests_group_status ON settlement_requests (group_id, status);

CREATE TABLE activity_events (
                                 id              BIGINT      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                 group_id        UUID        NOT NULL REFERENCES expense_groups (id),
                                 type            VARCHAR(40) NOT NULL CHECK (type ~ '^[A-Z_]+$'),
    actor_member_id UUID        REFERENCES members (id),
    transaction_id  UUID        REFERENCES transactions (id),
    settlement_id   UUID        REFERENCES settlement_requests (id),
    join_request_id UUID        REFERENCES join_requests (id),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_activity_events_group ON activity_events (group_id, id);

CREATE TRIGGER trg_activity_events_append_only
    BEFORE UPDATE OR DELETE ON activity_events
    FOR EACH ROW EXECUTE FUNCTION reject_ledger_change();