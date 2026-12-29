CREATE FUNCTION check_transaction_balanced() RETURNS trigger
    LANGUAGE plpgsql AS $$
DECLARE
txn_id      UUID;
    entry_count INT;
    total       BIGINT;
BEGIN
    IF TG_TABLE_NAME = 'transactions' THEN
        txn_id := NEW.id;
ELSE
        txn_id := NEW.transaction_id;
END IF;

SELECT count(*), coalesce(sum(amount), 0)
INTO entry_count, total
FROM entries
WHERE transaction_id = txn_id;

IF entry_count < 2 THEN
        RAISE EXCEPTION 'Transaction % has % entries, at least 2 are required', txn_id, entry_count
            USING ERRCODE = 'check_violation';
END IF;

    IF total <> 0 THEN
        RAISE EXCEPTION 'Entries of transaction % sum to %, not 0', txn_id, total
            USING ERRCODE = 'check_violation';
END IF;

RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER trg_transactions_balanced
    AFTER INSERT ON transactions
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION check_transaction_balanced();

CREATE CONSTRAINT TRIGGER trg_entries_balanced
    AFTER INSERT ON entries
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION check_transaction_balanced();