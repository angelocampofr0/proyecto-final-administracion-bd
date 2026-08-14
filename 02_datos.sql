-- =========================================================
-- 02_datos.sql
-- Datos de prueba (ficticios) para el caso Clínica
-- Total de registros: 41 (>= 30 requerido)
-- =========================================================

-- ---------------------------------------------------------
-- especialidades (5)
-- ---------------------------------------------------------
INSERT INTO especialidades (nombre) VALUES
('Medicina General'),
('Pediatría'),
('Cardiología'),
('Dermatología'),
('Ginecología');

-- ---------------------------------------------------------
-- pacientes (10)
-- ---------------------------------------------------------
INSERT INTO pacientes (nombre, fecha_nacimiento, telefono, email) VALUES
('Ana Torres Medina',       '1990-04-12', '6181234501', 'ana.torres@example.com'),
('Luis Fernández Ruiz',     '1985-11-03', '6181234502', 'luis.fernandez@example.com'),
('María López Cano',        '2001-02-20', '6181234503', 'maria.lopez@example.com'),
('Carlos Ramírez Ortiz',    '1978-07-15', '6181234504', 'carlos.ramirez@example.com'),
('Sofía Herrera Nava',      '1995-09-30', '6181234505', 'sofia.herrera@example.com'),
('Jorge Delgado Salas',     '1966-01-08', '6181234506', 'jorge.delgado@example.com'),
('Paola Chávez Ibarra',     '2010-06-22', '6181234507', 'paola.chavez@example.com'),
('Ricardo Nava Peña',       '1992-12-01', '6181234508', 'ricardo.nava@example.com'),
('Daniela Soto Aguilar',    '1988-03-17', '6181234509', 'daniela.soto@example.com'),
('Fernando Vega Muñoz',     '1974-10-25', '6181234510', 'fernando.vega@example.com');

-- ---------------------------------------------------------
-- medicos (6)
-- ---------------------------------------------------------
INSERT INTO medicos (nombre, cedula_profesional, id_especialidad, telefono) VALUES
('Dra. Patricia Gómez',   'CED-10234', 1, '6187001111'),
('Dr. Andrés Villalobos', 'CED-10235', 2, '6187001112'),
('Dra. Karla Espinoza',   'CED-10236', 3, '6187001113'),
('Dr. Manuel Ríos',       'CED-10237', 4, '6187001114'),
('Dra. Verónica Salinas', 'CED-10238', 5, '6187001115'),
('Dr. Héctor Domínguez',  'CED-10239', 1, '6187001116');

-- ---------------------------------------------------------
-- citas (12)
-- ---------------------------------------------------------
INSERT INTO citas (id_paciente, id_medico, fecha_hora, motivo, estado) VALUES
(1, 1, '2026-08-10 09:00', 'Consulta general',        'completada'),
(2, 3, '2026-08-10 10:00', 'Dolor en el pecho',        'completada'),
(3, 2, '2026-08-10 11:00', 'Revisión pediátrica',      'completada'),
(4, 4, '2026-08-11 09:30', 'Revisión de lunar',        'completada'),
(5, 5, '2026-08-11 10:30', 'Consulta ginecológica',    'confirmada'),
(6, 1, '2026-08-11 12:00', 'Chequeo anual',            'confirmada'),
(7, 2, '2026-08-12 09:00', 'Vacunación',               'pendiente'),
(8, 3, '2026-08-12 10:00', 'Seguimiento cardiológico', 'pendiente'),
(9, 6, '2026-08-12 11:30', 'Consulta general',         'pendiente'),
(10, 4, '2026-08-13 09:00', 'Alergia en la piel',      'cancelada'),
(1, 6, '2026-08-14 09:00', 'Seguimiento',              'pendiente'),
(3, 2, '2026-08-14 10:00', 'Control de crecimiento',   'pendiente');

-- ---------------------------------------------------------
-- pagos (8) - solo para citas completadas o confirmadas con pago realizado
-- ---------------------------------------------------------
INSERT INTO pagos (id_cita, monto, fecha_pago, metodo_pago) VALUES
(1, 350.00, '2026-08-10', 'efectivo'),
(2, 600.00, '2026-08-10', 'tarjeta'),
(3, 400.00, '2026-08-10', 'efectivo'),
(4, 450.00, '2026-08-11', 'transferencia'),
(5, 500.00, '2026-08-11', 'tarjeta'),
(6, 350.00, '2026-08-11', 'efectivo'),
(7, 300.00, '2026-08-12', 'efectivo'),
(8, 600.00, '2026-08-12', 'tarjeta');

-- Fin de 02_datos.sql
