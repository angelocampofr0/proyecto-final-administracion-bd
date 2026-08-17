-- =========================================================
-- 05_calidad_monitoreo.sql
-- Proyecto Final - Administración de Bases de Datos
-- Caso de estudio: Clínica / Agenda de citas
-- Descripción: Consultas de monitoreo del servidor (conexiones,
-- tamaño, EXPLAIN) y de revisión de calidad de los datos
-- (nulos, formatos inválidos, duplicados, relaciones).
-- =========================================================


-- #########################################################
-- PARTE A. MONITOREO
-- #########################################################

-- ---------------------------------------------------------
-- A.1 Conexiones activas a la base actual
-- ---------------------------------------------------------
SELECT  pid,
        usename       AS usuario,
        application_name,
        client_addr,
        state,
        query_start
FROM    pg_stat_activity
WHERE   datname = current_database();

-- ---------------------------------------------------------
-- A.2 Tamaño total de la base de datos
-- ---------------------------------------------------------
SELECT  current_database()                                   AS base,
        pg_size_pretty(pg_database_size(current_database())) AS tamano;

-- ---------------------------------------------------------
-- A.3 Tamaño de cada tabla (incluyendo índices)
-- ---------------------------------------------------------
SELECT  relname                                       AS tabla,
        pg_size_pretty(pg_total_relation_size(relid)) AS tamano_total,
        n_live_tup                                    AS filas_aprox
FROM    pg_stat_user_tables
ORDER BY pg_total_relation_size(relid) DESC;

-- ---------------------------------------------------------
-- A.4 Actividad de las tablas (altas/actualizaciones/borrados)
-- ---------------------------------------------------------
SELECT  relname   AS tabla,
        n_tup_ins AS insertados,
        n_tup_upd AS actualizados,
        n_tup_del AS borrados
FROM    pg_stat_user_tables
ORDER BY relname;

-- ---------------------------------------------------------
-- A.5 EXPLAIN de una consulta (agenda de citas pendientes)
-- Muestra el plan de ejecución: qué operaciones hace el motor,
-- en qué orden y cuánto tarda realmente.
-- ---------------------------------------------------------
EXPLAIN ANALYZE
SELECT  c.fecha_hora, p.nombre AS paciente, m.nombre AS medico
FROM        citas     c
JOIN        pacientes p ON p.id_paciente = c.id_paciente
JOIN        medicos   m ON m.id_medico   = c.id_medico
WHERE       c.estado = 'pendiente'
ORDER BY    c.fecha_hora;

-- Interpretación breve:
--   El motor lee la tabla citas (Seq Scan) y filtra estado='pendiente';
--   por cada cita usa la llave primaria (Index Scan) para traer el
--   paciente y el médico, y al final ordena por fecha_hora (Sort).
--   Con tan pocos registros la consulta tarda fracciones de milisegundo.
--   (Pega aquí la salida real de tu servidor como evidencia.)


-- #########################################################
-- PARTE B. REVISIÓN DE CALIDAD
-- (al menos 2 problemas posibles + consulta de verificación)
-- #########################################################

-- ---------------------------------------------------------
-- B.1 PROBLEMA 1 - Valores NULOS en datos de contacto
-- Un paciente sin teléfono NI correo no se puede localizar.
-- ---------------------------------------------------------
SELECT  id_paciente, nombre, telefono, email
FROM    pacientes
WHERE   telefono IS NULL
   AND  email    IS NULL;

-- ---------------------------------------------------------
-- B.2 PROBLEMA 2 - Formato inválido de teléfono
-- El teléfono debería tener exactamente 10 dígitos numéricos.
-- ---------------------------------------------------------
SELECT  id_paciente, nombre, telefono
FROM    pacientes
WHERE   telefono IS NOT NULL
  AND   telefono !~ '^[0-9]{10}$';

-- ---------------------------------------------------------
-- B.3 PROBLEMA 3 - Correos duplicados
-- Aunque email es UNIQUE, esta consulta audita duplicados.
-- ---------------------------------------------------------
SELECT  email, COUNT(*) AS veces
FROM    pacientes
WHERE   email IS NOT NULL
GROUP BY email
HAVING  COUNT(*) > 1;

-- ---------------------------------------------------------
-- B.4 PROBLEMA 4 - Relación incorrecta / regla de negocio
-- Citas 'completada' que NO tienen pago registrado.
-- ---------------------------------------------------------
SELECT  c.id_cita, p.nombre AS paciente, c.estado
FROM        citas     c
JOIN        pacientes p  ON p.id_paciente = c.id_paciente
LEFT JOIN   pagos     pg ON pg.id_cita    = c.id_cita
WHERE       c.estado = 'completada'
  AND       pg.id_pago IS NULL;

-- ---------------------------------------------------------
-- B.5 CONSULTA DE VERIFICACIÓN GLOBAL
-- Un tablero con el conteo de cada problema. Si todos los
-- contadores son 0, la base pasa la revisión de calidad.
-- ---------------------------------------------------------
SELECT
  (SELECT COUNT(*) FROM pacientes WHERE telefono IS NULL AND email IS NULL)      AS sin_contacto,
  (SELECT COUNT(*) FROM pacientes WHERE telefono IS NOT NULL
                                    AND telefono !~ '^[0-9]{10}$')               AS tel_invalido,
  (SELECT COUNT(*) FROM (SELECT email FROM pacientes WHERE email IS NOT NULL
                          GROUP BY email HAVING COUNT(*) > 1) d)                 AS correos_dup,
  (SELECT COUNT(*) FROM citas c LEFT JOIN pagos pg ON pg.id_cita = c.id_cita
                    WHERE c.estado = 'completada' AND pg.id_pago IS NULL)        AS completadas_sin_pago;

-- Fin de 05_calidad_monitoreo.sql
