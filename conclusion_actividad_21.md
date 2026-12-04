# Conclusión — Actividad 21

La vista normal conserva una fila por cuenta, incluso cuando no hay movimientos, y refleja los cambios de las tablas fuente en cada consulta. La vista materializada almacena grupos cuenta-mes observados y no inventa meses sin eventos. Su índice único debe cubrir account_id y month para identificar cada grupo y permitir un refresco concurrente.