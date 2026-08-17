-- =========================================================
-- 04_consultas.sql
-- Proyecto Final - Administración de Bases de Datos
-- Caso de estudio: Clínica / Agenda de citas
-- Descripción: Cinco consultas útiles para el caso,
-- incluyendo consultas con JOIN entre varias tablas.
-- =========================================================

-- ---------------------------------------------------------
-- Consulta 1 (JOIN de 3 tablas):
-- Agenda completa con paciente, médico y especialidad.
-- ---------------------------------------------------------
SELECT  c.id_cita,
        c.fecha_hora,
        p.nombre        AS paciente,
        m.nombre        AS medico,
        e.nombre        AS especialidad,
        c.estado
FROM        citas          c
JOIN        pacientes      p ON p.id_paciente     = c.id_paciente
JOIN        medicos        m ON m.id_medico        = c.id_medico
JOIN        especialidades e ON e.id_especialidad  = m.id_especialidad
ORDER BY    c.fecha_hora;

-- ---------------------------------------------------------
-- Consulta 2:
-- Total cobrado por método de pago (agregación).
-- ---------------------------------------------------------
SELECT  metodo_pago,
        COUNT(*)      AS num_pagos,
        SUM(monto)    AS total_cobrado
FROM        pagos
GROUP BY    metodo_pago
ORDER BY    total_cobrado DESC;

-- ---------------------------------------------------------
-- Consulta 3 (LEFT JOIN):
-- Citas y si ya tienen pago registrado o no.
-- ---------------------------------------------------------
SELECT  c.id_cita,
        p.nombre        AS paciente,
        c.estado,
        pg.monto,
        CASE WHEN pg.id_pago IS NULL THEN 'Sin pago' ELSE 'Pagada' END AS situacion_pago
FROM        citas      c
JOIN        pacientes  p  ON p.id_paciente = c.id_paciente
LEFT JOIN   pagos      pg ON pg.id_cita    = c.id_cita
ORDER BY    c.id_cita;

-- ---------------------------------------------------------
-- Consulta 4:
-- Número de citas atendidas por cada médico.
-- ---------------------------------------------------------
SELECT  m.nombre            AS medico,
        e.nombre            AS especialidad,
        COUNT(c.id_cita)    AS total_citas
FROM        medicos        m
JOIN        especialidades e ON e.id_especialidad = m.id_especialidad
LEFT JOIN   citas          c ON c.id_medico       = m.id_medico
GROUP BY    m.nombre, e.nombre
ORDER BY    total_citas DESC;

-- ---------------------------------------------------------
-- Consulta 5:
-- Pacientes con citas próximas (pendientes o confirmadas).
-- ---------------------------------------------------------
SELECT  p.nombre        AS paciente,
        p.telefono,
        c.fecha_hora,
        c.motivo,
        c.estado
FROM        citas      c
JOIN        pacientes  p ON p.id_paciente = c.id_paciente
WHERE       c.estado IN ('pendiente', 'confirmada')
ORDER BY    c.fecha_hora;

-- Fin de 04_consultas.sql
