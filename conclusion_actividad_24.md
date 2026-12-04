# Conclusión — Actividad 24

El ledger auxiliar conserva metadatos de origen y un payload JSONB con los valores anterior y nuevo. El trigger AFTER UPDATE registra únicamente cambios reales de balance y participa en la misma transacción que la actualización. Asignar nuevamente el mismo valor no produce un segundo evento.