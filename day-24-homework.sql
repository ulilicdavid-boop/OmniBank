-- Tarea 24: proteger el historial de transacciones contra UPDATE y DELETE.
CREATE OR REPLACE FUNCTION audit.fn_reject_transaction_history_change()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 RAISE EXCEPTION 'Historial inmutable: no se permite % sobre core.transactions',TG_OP;
END;
$$;
DROP TRIGGER IF EXISTS trg_transactions_immutable ON core.transactions;
CREATE TRIGGER trg_transactions_immutable
BEFORE UPDATE OR DELETE ON core.transactions
FOR EACH ROW EXECUTE FUNCTION audit.fn_reject_transaction_history_change();

DO $$
BEGIN
 BEGIN
  UPDATE core.transactions SET amount=amount+1
  WHERE transaction_id='10000000-0000-0000-0000-000000000001';
 EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'UPDATE rechazado: %',SQLERRM;
 END;
END;
$$;
SELECT transaction_id,amount,tx_type,account_id FROM core.transactions
WHERE transaction_id='10000000-0000-0000-0000-000000000001';

DO $$
BEGIN
 BEGIN
  DELETE FROM core.transactions
  WHERE transaction_id='10000000-0000-0000-0000-000000000001';
 EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'DELETE rechazado: %',SQLERRM;
 END;
END;
$$;
SELECT transaction_id,amount,tx_type,account_id FROM core.transactions
WHERE transaction_id='10000000-0000-0000-0000-000000000001';

SELECT event_id,event_type,payload,recorded_at
FROM audit.universal_cdc_ledger WHERE event_type='BALANCE_UPDATED' ORDER BY event_id;