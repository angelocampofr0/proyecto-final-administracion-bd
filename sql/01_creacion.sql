-- =========================================================
-- 01_creacion.sql
-- Proyecto Final - Administración de Bases de Datos
-- Caso de estudio: Clínica / Agenda de citas
-- Descripción: Creación de tablas, llaves primarias y
-- foráneas, restricciones de integridad e índices básicos.
-- =========================================================

-- Limpieza previa (útil para volver a correr el script en pruebas)
DROP TABLE IF EXISTS pagos CASCADE;
DROP TABLE IF EXISTS citas CASCADE;
DROP TABLE IF EXISTS medicos CASCADE;
DROP TABLE IF EXISTS pacientes CASCADE;
DROP TABLE IF EXISTS especialidades CASCADE;

-- ---------------------------------------------------------
-- Tabla: especialidades
-- Catálogo de especialidades médicas de la clínica
-- ---------------------------------------------------------
CREATE TABLE especialidades (
    id_especialidad SERIAL PRIMARY KEY,
    nombre          VARCHAR(50) NOT NULL UNIQUE
);

-- ---------------------------------------------------------
-- Tabla: pacientes
-- ---------------------------------------------------------
CREATE TABLE pacientes (
    id_paciente      SERIAL PRIMARY KEY,
    nombre           VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    telefono         VARCHAR(15),
    email            VARCHAR(100) UNIQUE,
    CONSTRAINT chk_fecha_nacimiento_valida
        CHECK (fecha_nacimiento <= CURRENT_DATE)
);

-- ---------------------------------------------------------
-- Tabla: medicos
-- ---------------------------------------------------------
CREATE TABLE medicos (
    id_medico           SERIAL PRIMARY KEY,
    nombre              VARCHAR(100) NOT NULL,
    cedula_profesional  VARCHAR(20) NOT NULL UNIQUE,
    id_especialidad     INT NOT NULL,
    telefono            VARCHAR(15),
    CONSTRAINT fk_medico_especialidad
        FOREIGN KEY (id_especialidad)
        REFERENCES especialidades (id_especialidad)
);

-- ---------------------------------------------------------
-- Tabla: citas
-- ---------------------------------------------------------
CREATE TABLE citas (
    id_cita     SERIAL PRIMARY KEY,
    id_paciente INT NOT NULL,
    id_medico   INT NOT NULL,
    fecha_hora  TIMESTAMP NOT NULL,
    motivo      VARCHAR(200),
    estado      VARCHAR(20) NOT NULL DEFAULT 'pendiente',
    CONSTRAINT fk_cita_paciente
        FOREIGN KEY (id_paciente) REFERENCES pacientes (id_paciente),
    CONSTRAINT fk_cita_medico
        FOREIGN KEY (id_medico) REFERENCES medicos (id_medico),
    CONSTRAINT chk_estado_valido
        CHECK (estado IN ('pendiente', 'confirmada', 'cancelada', 'completada')),
    -- Un médico no puede tener dos citas en la misma fecha y hora
    CONSTRAINT uq_medico_horario UNIQUE (id_medico, fecha_hora)
);

-- ---------------------------------------------------------
-- Tabla: pagos
-- Relación 1:1 con citas (una cita genera a lo mucho un pago)
-- ---------------------------------------------------------
CREATE TABLE pagos (
    id_pago      SERIAL PRIMARY KEY,
    id_cita      INT NOT NULL UNIQUE,
    monto        NUMERIC(8,2) NOT NULL,
    fecha_pago   DATE NOT NULL DEFAULT CURRENT_DATE,
    metodo_pago  VARCHAR(20) NOT NULL,
    CONSTRAINT fk_pago_cita
        FOREIGN KEY (id_cita) REFERENCES citas (id_cita),
    CONSTRAINT chk_monto_positivo
        CHECK (monto > 0),
    CONSTRAINT chk_metodo_pago_valido
        CHECK (metodo_pago IN ('efectivo', 'tarjeta', 'transferencia'))
);

-- ---------------------------------------------------------
-- Índices básicos para consultas frecuentes
-- ---------------------------------------------------------
CREATE INDEX idx_citas_fecha_hora ON citas (fecha_hora);
CREATE INDEX idx_citas_paciente   ON citas (id_paciente);
CREATE INDEX idx_medicos_especialidad ON medicos (id_especialidad);

-- Fin de 01_creacion.sql
