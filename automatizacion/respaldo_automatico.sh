#!/bin/bash
PGHOST="localhost"
PGPORT="5434"
PGUSER="postgres"
DBNAME="proyecto_final_bd"
DESTINO="$HOME/Documentos/respaldos_clinica"
mkdir -p "$DESTINO"
FECHA=$(date +%Y%m%d_%H%M%S)
echo "============================================"
echo " Respaldo automatico - $DBNAME  ($FECHA)"
echo "============================================"
pg_dump -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$DBNAME" -F c -f "$DESTINO/${DBNAME}_${FECHA}.dump"
if [ $? -eq 0 ]; then echo "[OK] Respaldo: ${DBNAME}_${FECHA}.dump"; else echo "[ERROR] Fallo el respaldo."; fi
DIR_SCRIPT="$(cd "$(dirname "$0")" && pwd)"
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$DBNAME" -f "$DIR_SCRIPT/reporte.sql" > "$DESTINO/reporte_${FECHA}.txt" 2>&1
if [ $? -eq 0 ]; then echo "[OK] Reporte: reporte_${FECHA}.txt"; else echo "[ERROR] Fallo el reporte."; fi
echo "Archivos en: $DESTINO"
