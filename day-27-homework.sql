-- Tarea 27: política UPDATE con USING y WITH CHECK.
GRANT UPDATE(balance) ON core.accounts TO omnibank_app;
DROP POLICY IF EXISTS accounts_update_by_customer ON core.accounts;
CREATE POLICY accounts_update_by_customer ON core.accounts
FOR UPDATE TO omnibank_app
USING(customer_id=NULLIF(current_setting('omnibank.customer_id',true),'')::uuid AND is_active)
WITH CHECK(customer_id=NULLIF(current_setting('omnibank.customer_id',true),'')::uuid AND is_active);

BEGIN;
SET LOCAL ROLE omnibank_app;
SELECT set_config('omnibank.customer_id','11111111-1111-1111-1111-111111111111',true);
SELECT account_number,customer_id FROM core.accounts ORDER BY account_number;
UPDATE core.accounts SET balance=balance+1
WHERE account_number='ACCT-1001' RETURNING account_number,balance;
UPDATE core.accounts SET balance=balance+1
WHERE account_number='ACCT-2001' RETURNING account_number,balance;
ROLLBACK;

SELECT account_number,balance FROM core.accounts
WHERE account_number IN ('ACCT-1001','ACCT-2001') ORDER BY account_number;
-- USING filtra la fila origen; WITH CHECK valida el estado resultante.