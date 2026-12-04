# Conclusión — Actividad 27

La política RLS limita la lectura de cuentas según el customer_id guardado en el contexto transaccional. Sin contexto, el rol de aplicación no ve filas; con el UUID de John, ve únicamente sus cuentas. SET LOCAL ROLE y set_config con alcance local, seguidos de ROLLBACK, evitan que el contexto de prueba permanezca en la sesión.