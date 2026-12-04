# Conclusión — Actividad 22

La función encapsula el volumen bruto de eventos asociados a las cuentas de un titular. Se declara STABLE porque consulta tablas y COALESCE define el cero para titulares sin movimientos o sin cuentas. Ese cero describe ausencia de volumen registrado; no representa el saldo ni demuestra por sí solo que exista una cuenta.