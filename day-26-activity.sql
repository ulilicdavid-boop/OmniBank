-- Actividad 26: GIN, BRIN, GiST y refresco de materializada.
CREATE INDEX IF NOT EXISTS ix_cdc_payload_gin ON audit.universal_cdc_ledger USING gin(payload);
CREATE INDEX IF NOT EXISTS ix_cdc_recorded_at_brin ON audit.universal_cdc_ledger USING brin(recorded_at);
CREATE INDEX IF NOT EXISTS ix_transactions_description_gin
ON core.transactions USING gin(to_tsvector('spanish',COALESCE(description,'')));

CREATE TABLE IF NOT EXISTS audit.review_windows (
 window_id bigserial PRIMARY KEY,review_period tstzrange NOT NULL
);
INSERT INTO audit.review_windows(review_period)
SELECT tstzrange('2026-09-01 00:00+00','2026-10-01 00:00+00','[)')
WHERE NOT EXISTS(SELECT 1 FROM audit.review_windows);
CREATE INDEX IF NOT EXISTS ix_review_windows_period_gist
ON audit.review_windows USING gist(review_period);

SELECT event_id,record_id,payload,recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance';
EXPLAIN (ANALYZE,BUFFERS)
SELECT event_id FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance';

SELECT event_id,recorded_at FROM audit.universal_cdc_ledger
WHERE recorded_at>=CURRENT_TIMESTAMP-INTERVAL '30 days';
EXPLAIN (ANALYZE,BUFFERS)
SELECT event_id FROM audit.universal_cdc_ledger
WHERE recorded_at>=CURRENT_TIMESTAMP-INTERVAL '30 days';

SELECT transaction_id,description FROM core.transactions
WHERE to_tsvector('spanish',COALESCE(description,'')) @@ plainto_tsquery('spanish','retiro');
EXPLAIN (ANALYZE,BUFFERS)
SELECT transaction_id FROM core.transactions
WHERE to_tsvector('spanish',COALESCE(description,'')) @@ plainto_tsquery('spanish','retiro');

SELECT window_id,review_period FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';
SELECT window_id,review_period FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-10-01 00:00+00';
EXPLAIN (ANALYZE,BUFFERS)
SELECT window_id FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT SUM(tx_count) AS eventos,SUM(gross_volume) AS volumen
FROM analytics.mv_monthly_account_volume;