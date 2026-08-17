-- =========================================================
-- 03_usuarios_permisos.sql
-- Proyecto Final - Administración de Bases de Datos
-- Caso de estudio: Clínica / Agenda de citas
-- Descripción: Creación de dos usuarios con privilegio
-- mínimo (consulta y captura), asignación de permisos por
-- capas y pruebas de acceso con SET ROLE.
-- =========================================================
-- NOTA: Las contraseñas son ficticias, solo para la práctica.

-- ---------------------------------------------------------
-- Limpieza previa (útil para volver a correr el script)
-- Solo revoca/elimina si los roles ya existían.
-- ---------------------------------------------------------
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'clinica_consulta') THEN
        REVOKE ALL ON ALL TABLES IN SCHEMA public FROM clinica_consulta;
        REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM clinica_consulta;
        REVOKE ALL ON SCHEMA public FROM clinica_consulta;
        REVOKE ALL ON DATABASE proyecto_final_bd FROM clinica_consulta;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'clinica_captura') THEN
        REVOKE ALL ON ALL TABLES IN SCHEMA public FROM clinica_captura;
        REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM clinica_captura;
        REVOKE ALL ON SCHEMA public FROM clinica_captura;
        REVOKE ALL ON DATABASE proyecto_final_bd FROM clinica_captura;
    END IF;
END $$;

DROP ROLE IF EXISTS clinica_consulta;
DROP ROLE IF EXISTS clinica_captura;

-- ---------------------------------------------------------
-- Usuario 1: clinica_consulta (solo lectura)
-- Usuario 2: clinica_captura  (lectura + alta/edición)
-- ---------------------------------------------------------
CREATE ROLE clinica_consulta LOGIN PASSWORD 'consulta_demo_123';
CREATE ROLE clinica_captura  LOGIN PASSWORD 'captura_demo_123';

COMMENT ON ROLE clinica_consulta IS 'Usuario de solo lectura (reportes / consultas)';
COMMENT ON ROLE clinica_captura  IS 'Usuario de captura (recepción: alta y edición de datos)';

-- ---------------------------------------------------------
-- Permisos por capas (privilegio mínimo):
--   CONNECT (base) -> USAGE (esquema) -> permiso (tablas)
-- ---------------------------------------------------------

-- Conexión a la base (ambos)
GRANT CONNECT ON DATABASE proyecto_final_bd TO clinica_consulta, clinica_captura;

-- Uso del esquema public (ambos)
GRANT USAGE ON SCHEMA public TO clinica_consulta, clinica_captura;

-- Consulta: solo SELECT sobre todas las tablas
GRANT SELECT ON ALL TABLES IN SCHEMA public TO clinica_consulta;

-- Captura: SELECT + INSERT + UPDATE (sin DELETE ni cambios de estructura)
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO clinica_captura;

-- Captura necesita las secuencias para que los SERIAL generen su id al insertar
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO clinica_captura;

-- ---------------------------------------------------------
-- Comprobación de permisos asignados
-- (muestra qué puede hacer cada usuario en cada tabla)
-- ---------------------------------------------------------
SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee IN ('clinica_consulta', 'clinica_captura')
ORDER BY grantee, table_name, privilege_type;

-- ---------------------------------------------------------
-- Prueba 1: usuario de CONSULTA (solo lectura)
-- ---------------------------------------------------------
SET ROLE clinica_consulta;

-- (A) Debe FUNCIONAR: leer datos
SELECT id_paciente, nombre FROM pacientes ORDER BY id_paciente LIMIT 3;

-- (B) Debe FALLAR: insertar (no tiene permiso). Se atrapa el error
--     a propósito para que el script no se detenga y quede la evidencia.
DO $$
BEGIN
    INSERT INTO especialidades (nombre) VALUES ('Prueba no permitida');
    RAISE NOTICE 'ERROR DE PRUEBA: consulta SÍ pudo insertar (no debería).';
EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'OK: clinica_consulta NO puede insertar (permiso denegado, como se esperaba).';
END $$;

RESET ROLE;

-- ---------------------------------------------------------
-- Prueba 2: usuario de CAPTURA (lectura + alta/edición)
-- ---------------------------------------------------------
SET ROLE clinica_captura;

-- (A) Debe FUNCIONAR: insertar una especialidad nueva
INSERT INTO especialidades (nombre) VALUES ('Nutrición');

-- (B) Debe FUNCIONAR: actualizar un dato
UPDATE pacientes SET telefono = '6180000000' WHERE id_paciente = 1;

-- (C) Debe FALLAR: borrar (captura no tiene DELETE)
DO $$
BEGIN
    DELETE FROM especialidades WHERE nombre = 'Nutrición';
    RAISE NOTICE 'ERROR DE PRUEBA: captura SÍ pudo borrar (no debería).';
EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'OK: clinica_captura NO puede borrar (permiso denegado, como se esperaba).';
END $$;

RESET ROLE;

-- ---------------------------------------------------------
-- Limpieza de los datos de prueba (dejar la base como estaba)
-- ---------------------------------------------------------
DELETE FROM especialidades WHERE nombre = 'Nutrición';
UPDATE pacientes SET telefono = '6181234501' WHERE id_paciente = 1;

-- Fin de 03_usuarios_permisos.sql
