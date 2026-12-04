-- Tarea 25: índices parciales para retiros y cuentas activas.
CREATE INDEX IF NOT EXISTS ix_transactions_withdrawal_50
ON core.transactions(account_id,tx_timestamp DESC)
WHERE tx_type='WITHDRAWAL' AND amount>=50;
CREATE INDEX IF NOT EXISTS ix_accounts_active_number
ON core.accounts(account_number) WHERE is_active;

SELECT a.account_number,t.amount,t.tx_timestamp,t.transaction_id
FROM core.accounts a JOIN core.transactions t USING(account_id)
WHERE a.account_number='ACCT-1001' AND t.tx_type='WITHDRAWAL' AND t.amount>=50
ORDER BY t.tx_timestamp,t.transaction_id;
EXPLAIN (ANALYZE,BUFFERS)
SELECT a.account_number,t.amount,t.tx_timestamp,t.transaction_id
FROM core.accounts a JOIN core.transactions t USING(account_id)
WHERE a.account_number='ACCT-1001' AND t.tx_type='WITHDRAWAL' AND t.amount>=50
ORDER BY t.tx_timestamp,t.transaction_id;

SELECT account_number,customer_id,is_active FROM core.accounts
WHERE account_number='ACCT-1001' AND is_active;
EXPLAIN (ANALYZE,BUFFERS)
SELECT account_number,customer_id,is_active FROM core.accounts
WHERE account_number='ACCT-1001' AND is_active;
-- El Seq Scan puede ser óptimo en tablas pequeñas; los índices no alteran las filas devueltas.