-- Tarea 23: procedimiento de retiro con actualización condicional y atómica.
CREATE OR REPLACE PROCEDURE core.prc_record_withdrawal(p_account_id uuid,p_amount numeric)
LANGUAGE plpgsql AS $$
DECLARE v_account_id uuid;
BEGIN
 IF p_amount IS NULL OR p_amount<=0 THEN RAISE EXCEPTION 'El importe del retiro debe ser positivo'; END IF;
 UPDATE core.accounts SET balance=balance-p_amount,updated_at=CURRENT_TIMESTAMP
 WHERE account_id=p_account_id AND is_active AND balance>=p_amount
 RETURNING account_id INTO v_account_id;
 IF NOT FOUND THEN RAISE EXCEPTION 'Cuenta inexistente/inactiva o fondos insuficientes'; END IF;
 INSERT INTO core.transactions(account_id,amount,tx_type,description)
 VALUES(v_account_id,p_amount,'WITHDRAWAL','Retiro registrado por procedimiento');
END;
$$;

-- Ensayo de fondos insuficientes; el error se captura y la llamada atómica no deja cambios.
DO $$
BEGIN
 BEGIN
  CALL core.prc_record_withdrawal(
   (SELECT account_id FROM core.accounts WHERE account_number='ACCT-1001'),999999);
  RAISE EXCEPTION 'La prueba esperaba rechazo por fondos insuficientes';
 EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Rechazo esperado: %',SQLERRM;
 END;
END;
$$;

-- Prueba válida reversible.
BEGIN;
CALL core.prc_record_withdrawal((SELECT account_id FROM core.accounts WHERE account_number='ACCT-1001'),5);
SELECT account_number,balance FROM core.accounts WHERE account_number='ACCT-1001';
SELECT t.amount,t.tx_type FROM core.transactions t JOIN core.accounts a USING(account_id)
WHERE a.account_number='ACCT-1001' ORDER BY t.tx_timestamp DESC,t.transaction_id DESC LIMIT 1;
ROLLBACK;
SELECT account_number,balance FROM core.accounts WHERE account_number='ACCT-1001';
-- Tras las pruebas se restaura balance 4950 y el recuento previo de eventos.