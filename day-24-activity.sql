-- Actividad 24: ledger CDC y trigger AFTER UPDATE de balance.
CREATE SCHEMA IF NOT EXISTS audit;
CREATE TABLE IF NOT EXISTS audit.universal_cdc_ledger (
 event_id bigserial PRIMARY KEY,source_table text NOT NULL,event_type text NOT NULL,
 record_id uuid NOT NULL,payload jsonb NOT NULL,recorded_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION audit.fn_capture_account_balance()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF OLD.balance IS DISTINCT FROM NEW.balance THEN
  INSERT INTO audit.universal_cdc_ledger(source_table,event_type,record_id,payload)
  VALUES('core.accounts','BALANCE_UPDATED',NEW.account_id,
         jsonb_build_object('old_balance',OLD.balance,'new_balance',NEW.balance));
 END IF;
 RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_accounts_balance_cdc ON core.accounts;
CREATE TRIGGER trg_accounts_balance_cdc
AFTER UPDATE OF balance ON core.accounts
FOR EACH ROW EXECUTE FUNCTION audit.fn_capture_account_balance();

-- Ajuste idempotente: solo modifica ACCT-3001 si conserva balance cero.
UPDATE core.accounts SET balance=1,updated_at=CURRENT_TIMESTAMP
WHERE account_number='ACCT-3001' AND balance=0;

SELECT event_id,source_table,event_type,record_id,payload,recorded_at
FROM audit.universal_cdc_ledger
WHERE record_id=(SELECT account_id FROM core.accounts WHERE account_number='ACCT-3001')
  AND event_type='BALANCE_UPDATED' ORDER BY event_id;

-- Reasignar el mismo valor no genera un segundo evento.
UPDATE core.accounts SET balance=1
WHERE account_number='ACCT-3001' AND balance=1;
SELECT COUNT(*) AS eventos_cdc FROM audit.universal_cdc_ledger
WHERE record_id=(SELECT account_id FROM core.accounts WHERE account_number='ACCT-3001')
  AND event_type='BALANCE_UPDATED';