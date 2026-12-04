# Conclusión — Actividad 17

El marco ROWS de una fila anterior más la actual calcula la suma móvil de hasta dos eventos. El promedio excluye la observación actual de toda la partición, por lo que compara cada movimiento con los demás eventos de su cuenta. Cuando no hay otras filas, AVG devuelve NULL: no significa un volumen igual a cero.