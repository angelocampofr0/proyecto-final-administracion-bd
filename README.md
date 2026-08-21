# Proyecto Final — Administración de Bases de Datos

## 1. Nombre del proyecto e integrantes

**Proyecto:** Administración de una base de datos PostgreSQL — Clínica / Agenda de citas
**Base de datos:** `proyecto_final_bd`
**Integrantes:**
- Ocampo Franco Angel Gustavo
- Rodriguez Rivera Jose Antonio

## 2. Descripción breve del caso y objetivo de la base de datos

Se modela el caso de una **clínica con agenda de citas**. La base permite
registrar pacientes, médicos y sus especialidades, programar citas entre
ellos y llevar el control de los pagos asociados a cada consulta.

El objetivo es administrar de forma completa esta base: desde su
creación, pasando por el control de acceso de distintos tipos de
usuario, hasta tareas de mantenimiento como respaldo, restauración,
importación/exportación y monitoreo.

## 3. Diagrama o imagen del modelo relacional

```mermaid
erDiagram
    ESPECIALIDADES ||--o{ MEDICOS : "tiene"
    MEDICOS        ||--o{ CITAS   : "atiende"
    PACIENTES      ||--o{ CITAS   : "agenda"
    CITAS          ||--o| PAGOS   : "genera"

    ESPECIALIDADES {
        int     id_especialidad PK
        varchar nombre UK
    }
    PACIENTES {
        int     id_paciente PK
        varchar nombre
        date    fecha_nacimiento
        varchar telefono
        varchar email UK
    }
    MEDICOS {
        int     id_medico PK
        varchar nombre
        varchar cedula_profesional UK
        int     id_especialidad FK
        varchar telefono
    }
    CITAS {
        int       id_cita PK
        int       id_paciente FK
        int       id_medico FK
        timestamp fecha_hora
        varchar   motivo
        varchar   estado
    }
    PAGOS {
        int     id_pago PK
        int     id_cita FK,UK
        numeric monto
        date    fecha_pago
        varchar metodo_pago
    }
```

**Tablas y relaciones (resumen):**
- `especialidades` (1) → (N) `medicos`
- `pacientes` (1) → (N) `citas`
- `medicos` (1) → (N) `citas`
- `citas` (1) → (1) `pagos`

## 4. Requisitos para ejecutar el proyecto

- PostgreSQL 15 o superior (probado en PostgreSQL 17)
- Cliente `psql` o una herramienta gráfica como DBeaver / pgAdmin
- Utilidades `pg_dump` y `pg_restore` (incluidas con PostgreSQL)

## 5. Orden de ejecución de los scripts SQL

Ejecutar en este orden, conectado a la base `proyecto_final_bd`:

```
sql/01_creacion.sql        -- crea tablas, relaciones, restricciones e índices
sql/02_datos.sql           -- inserta datos de prueba (41 registros)
sql/03_usuarios_permisos.sql
sql/04_consultas.sql
sql/05_calidad_monitoreo.sql
```

## 6. Procedimientos de respaldo, restauración, importación, exportación y automatización

- **Respaldo y restauración:** ver [`respaldo_restauracion/procedimiento.md`](respaldo_restauracion/procedimiento.md)
- **Importación y exportación:** ver [`importacion_exportacion/procedimiento.md`](importacion_exportacion/procedimiento.md).
  Se exporta la tabla `pacientes` a CSV y se importa un CSV de especialidades.
  Los archivos de ejemplo (`pacientes_export.csv` y `nuevas_especialidades.csv`)
  están en esa carpeta.
- **Automatización:** ver [`automatizacion/procedimiento.md`](automatizacion/procedimiento.md).
  El script `respaldo_automatico.sh` genera, en cada ejecución, un respaldo con
  nombre por fecha (`pg_dump`) y un reporte de estado en `.txt`. Puede
  programarse con `cron`. No contiene contraseñas (la autenticación se resuelve
  con `~/.pgpass`, que no se sube al repositorio).

## 7. Explicación de las pruebas de usuarios, monitoreo y calidad

**Usuarios y permisos** (`sql/03_usuarios_permisos.sql`). Se crearon dos
usuarios con el principio de **privilegio mínimo** (permisos por capas:
`CONNECT` → `USAGE` → permiso sobre la tabla):

- `clinica_consulta`: solo lectura (`SELECT`). Se comprueba con `SET ROLE` que
  puede consultar pero **no** puede insertar.
- `clinica_captura`: `SELECT`, `INSERT` y `UPDATE`. Se comprueba que puede dar
  de alta y editar, pero **no** puede borrar.

Las contraseñas usadas son ficticias, solo para la práctica.

**Monitoreo** (`sql/05_calidad_monitoreo.sql`). Se revisan las conexiones
activas (`pg_stat_activity`), el tamaño de la base y de cada tabla, y la
actividad de las tablas. Se aplica `EXPLAIN ANALYZE` a la consulta de la agenda
y se interpreta su plan de ejecución.

**Calidad** (`sql/05_calidad_monitoreo.sql`). Se detectan posibles problemas de
datos: pacientes sin contacto (nulos), teléfonos con formato inválido, correos
duplicados y citas completadas sin pago. Se incluye una consulta de
verificación global que resume, en un solo renglón, cuántos problemas de cada
tipo hay (idealmente, todos en cero).

Las evidencias (capturas) de estas pruebas están en la carpeta `evidencias/`.

## 8. Enlace a la sección teórica de MongoDB

Ver [`teoria_mongodb/fundamentos.md`](teoria_mongodb/fundamentos.md)

## 9. Conclusiones y fuentes consultadas

Con este proyecto se cubrieron las tareas centrales de administración de una
base PostgreSQL sobre un caso realista: creación con restricciones de
integridad, control de acceso con usuarios diferenciados y privilegio mínimo,
respaldo y restauración, importación/exportación reproducible, automatización de
respaldos y reportes, y consultas de monitoreo y calidad para vigilar la
integridad de los datos. El ejercicio muestra por qué separar permisos por tipo
de usuario y automatizar los respaldos son prácticas clave para operar una base
de datos de forma segura y confiable.

**Fuentes consultadas:**
- Documentación oficial de PostgreSQL: https://www.postgresql.org/docs/
- Documentación oficial de MongoDB: https://www.mongodb.com/docs/manual/

---

**Declaración de uso de IA:** se utilizó IA (Claude, de Anthropic) como
apoyo para el diseño de los scripts SQL, la documentación de
procedimientos y la redacción de la sección teórica de MongoDB. Todo el
contenido fue revisado y comprendido por los integrantes antes de la
entrega.
