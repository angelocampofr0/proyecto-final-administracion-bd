\echo ============================================
\echo   REPORTE DE ESTADO - proyecto_final_bd
\echo ============================================
\echo --- Tamano de la base ---
SELECT pg_size_pretty(pg_database_size(current_database())) AS tamano_base;
\echo --- Registros por tabla ---
SELECT 'especialidades' AS tabla, COUNT(*) FROM especialidades
UNION ALL SELECT 'pacientes', COUNT(*) FROM pacientes
UNION ALL SELECT 'medicos',   COUNT(*) FROM medicos
UNION ALL SELECT 'citas',     COUNT(*) FROM citas
UNION ALL SELECT 'pagos',     COUNT(*) FROM pagos;
\echo --- Citas por estado ---
SELECT estado, COUNT(*) AS total FROM citas GROUP BY estado ORDER BY total DESC;
\echo --- Ingresos totales cobrados ---
SELECT COALESCE(SUM(monto), 0) AS ingresos_totales FROM pagos;
\echo --- Mantenimiento: ANALYZE ---
ANALYZE;
\echo Mantenimiento (ANALYZE) completado.
