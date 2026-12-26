CREATE TABLE expense_items (
                               id             UUID        PRIMARY KEY,
                               transaction_id UUID        NOT NULL REFERENCES transactions (id),
                               position       SMALLINT    NOT NULL CHECK (position >= 0),
                               name           VARCHAR(80) NOT NULL CHECK (length(trim(name)) > 0),
                               amount         BIGINT      NOT NULL CHECK (amount > 0),
                               split_mode     VARCHAR(12) NOT NULL CHECK (split_mode IN ('EQUAL', 'SHARES', 'PROPORTIONAL')),
                               UNIQUE (transaction_id, position)
);

CREATE TABLE item_shares (
                             item_id   UUID   NOT NULL REFERENCES expense_items (id),
                             member_id UUID   NOT NULL REFERENCES members (id),
                             shares    BIGINT NOT NULL CHECK (shares > 0),
                             PRIMARY KEY (item_id, member_id)
);

CREATE TRIGGER trg_expense_items_append_only
    BEFORE UPDATE OR DELETE ON expense_items
    FOR EACH ROW EXECUTE FUNCTION reject_ledger_change();

CREATE TRIGGER trg_item_shares_append_only
    BEFORE UPDATE OR DELETE ON item_shares
    FOR EACH ROW EXECUTE FUNCTION reject_ledger_change();