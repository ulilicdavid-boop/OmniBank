-- Actividad 21: vista actual por cuenta y materializada por cuenta-mes.
CREATE SCHEMA IF NOT EXISTS analytics;
CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT a.account_id,a.account_number,a.customer_id,a.currency,a.account_type,a.balance,a.is_active,
       COUNT(t.transaction_id) AS tx_count,COALESCE(SUM(t.amount),0) AS gross_volume
FROM core.accounts a LEFT JOIN core.transactions t USING(account_id)
GROUP BY a.account_id,a.account_number,a.customer_id,a.currency,a.account_type,a.balance,a.is_active;

CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_monthly_account_volume AS
SELECT account_id,date_trunc('month',tx_timestamp)::date AS month,
       COUNT(*) AS tx_count,SUM(amount) AS gross_volume
FROM core.transactions GROUP BY account_id,date_trunc('month',tx_timestamp)::date;
CREATE UNIQUE INDEX IF NOT EXISTS ux_mv_monthly_account_volume_account_month
ON analytics.mv_monthly_account_volume(account_id,month);

SELECT COUNT(*) AS cuentas_en_vista FROM analytics.vw_customer_activity;
SELECT COUNT(*) AS grupos_cuenta_mes,SUM(tx_count) AS eventos,SUM(gross_volume) AS volumen
FROM analytics.mv_monthly_account_volume;
SELECT * FROM analytics.vw_customer_activity ORDER BY account_number;
SELECT * FROM analytics.mv_monthly_account_volume ORDER BY account_id,month;