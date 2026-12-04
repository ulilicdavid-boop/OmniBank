# Conclusión — Actividad 16

La carga incremental usa identificadores estables como claves de idempotencia, por lo que puede repetirse sin duplicar eventos ni modificar balances. El ranking se calcula después de agregar los importes por cuenta, de modo que cada cuenta constituye una sola observación. LAG y LEAD, en cambio, operan sobre eventos ordenados cronológicamente con desempate estable.