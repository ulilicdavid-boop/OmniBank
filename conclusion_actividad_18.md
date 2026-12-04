# Conclusión — Actividad 18

ROLLUP produce detalle por moneda y tipo, subtotal por moneda y total general. GROUPING SETS permite solicitar explícitamente los niveles que requiere el reporte. Las marcas GROUPING distinguen un NULL que representa subtotal de un valor NULL de origen. El total se valida contra SUM(balance) directo; sumar todas las filas del reporte volvería a contar saldos.