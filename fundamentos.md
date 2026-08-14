# Fundamentos de MongoDB

**Proyecto:** Administración de una base de datos PostgreSQL
**Caso de estudio:** Clínica / Agenda de citas
**Nota:** Esta sección es únicamente teórica y de investigación, tal como
lo indica el punto 1 del documento del proyecto. No se instaló ni
configuró MongoDB en ningún momento.

---

## 1. ¿Qué es una base de datos no relacional y qué es MongoDB?

Una base de datos no relacional (también llamada NoSQL) es un tipo de
base de datos que no organiza la información en tablas fijas con filas y
columnas como lo hace un motor relacional (por ejemplo PostgreSQL). En
lugar de eso, guarda la información en estructuras más flexibles, que
pueden variar de un registro a otro sin necesidad de que todos compartan
exactamente los mismos campos.

MongoDB es uno de los motores no relacionales más usados actualmente.
Pertenece a la categoría de bases de datos **orientadas a documentos**:
en vez de guardar la información en tablas, la guarda en documentos con
formato similar a JSON, agrupados en colecciones.

## 2. ¿Qué son una colección, un documento y un campo?

- **Documento:** es la unidad básica de información en MongoDB.
  Equivale, de forma aproximada, a lo que sería una "fila" en una base
  relacional, pero con la diferencia de que su estructura puede cambiar
  de un documento a otro. Un documento se representa en un formato
  parecido a JSON, llamado BSON.
- **Campo:** es cada uno de los pares "nombre-valor" que forman un
  documento. Sería el equivalente aproximado a una "columna", aunque en
  MongoDB los campos no están obligados a existir en todos los
  documentos de la misma colección.
- **Colección:** es un conjunto de documentos agrupados, normalmente
  porque representan el mismo tipo de información (por ejemplo, todos
  los documentos de bitácoras de un consultorio). Sería el equivalente
  aproximado a una "tabla", pero sin un esquema fijo obligatorio.

## 3. Diferencias principales entre una tabla relacional y una colección de documentos

| Aspecto | Tabla relacional (PostgreSQL) | Colección de documentos (MongoDB) |
|---|---|---|
| Estructura | Fija: todas las filas comparten las mismas columnas, definidas de antemano | Flexible: cada documento puede tener campos distintos |
| Relaciones | Se manejan con llaves foráneas entre tablas separadas | Es común "anidar" la información relacionada dentro del mismo documento |
| Validación de datos | El motor obliga tipos de dato, restricciones y relaciones (CHECK, FK, UNIQUE) | La validación es opcional y depende más de la aplicación |
| Consultas | Se usa SQL, con JOIN entre tablas | Se usan consultas basadas en el propio documento, generalmente sin necesidad de "unir" varias colecciones |
| Cambios de estructura | Modificar una tabla existente puede ser costoso (ALTER TABLE) | Agregar un campo nuevo a nuevos documentos no afecta a los anteriores |

En resumen, una base relacional prioriza el orden, la consistencia y las
relaciones estrictas entre datos, mientras que una base de documentos
prioriza la flexibilidad y la rapidez para adaptarse a información que
cambia de forma.

## 4. Dos ventajas y dos limitaciones de MongoDB

**Ventajas:**
1. Flexibilidad de esquema: permite guardar información que no siempre
   tiene la misma forma, sin tener que rediseñar la base cada vez que
   cambia un requerimiento.
2. Facilidad para escalar horizontalmente (repartir la base entre varios
   servidores), lo cual es útil cuando el volumen de datos crece mucho.

**Limitaciones:**
1. Al no exigir un esquema fijo ni relaciones estrictas entre
   colecciones, es más fácil que se acumulen datos inconsistentes o
   duplicados si la aplicación no los controla bien.
2. Las operaciones que combinan información de varias colecciones (el
   equivalente a un JOIN) son menos naturales y, en general, menos
   eficientes que en una base relacional.

## 5. ¿En qué situaciones conviene usar PostgreSQL y en cuáles MongoDB?

**Conviene PostgreSQL cuando:**
- La información tiene una estructura clara y estable (como pacientes,
  médicos o citas, que siempre tienen los mismos datos básicos).
- Es importante garantizar integridad y consistencia estricta entre
  datos relacionados (por ejemplo, que no exista una cita sin paciente).
- Se necesitan reportes y consultas complejas que combinan varias
  tablas.

**Conviene MongoDB cuando:**
- La información varía mucho de un registro a otro y sería incómodo
  representarla en columnas fijas.
- Se prioriza la velocidad de desarrollo y la flexibilidad ante cambios
  frecuentes de requerimientos.
- Se maneja un gran volumen de datos que se necesita distribuir en
  varios servidores.

## 6. Dentro del caso elegido, ¿qué información podría almacenarse en MongoDB y por qué?

En el caso de la clínica, toda la información "estructurada" (pacientes,
médicos, especialidades, citas y pagos) tiene sentido seguir
almacenándola en PostgreSQL, ya que son datos con una forma fija y
relaciones claras entre sí.

Sin embargo, existe información que por naturaleza es más variable y que
podría convenir manejar en MongoDB, por ejemplo:

- **Bitácoras o notas de evolución del paciente:** cada consulta puede
  generar observaciones distintas del médico (síntomas, diagnóstico,
  tratamiento sugerido, archivos adjuntos), y no todas las consultas
  necesitan exactamente los mismos campos.
- **Eventos o historial de una cita:** por ejemplo, registrar cada
  cambio de estado de una cita (creada, confirmada, reagendada,
  cancelada) con su fecha, motivo y quién hizo el cambio, sin tener que
  definir de antemano cuántos eventos tendrá cada cita.

Esta información se relaciona con la cita o el paciente correspondiente
mediante su identificador (`id_cita` o `id_paciente`), pero no necesita
vivir dentro de una tabla relacional porque su estructura cambia
constantemente.

## 7. Ejemplo de un registro del proyecto como documento JSON

Ejemplo de cómo podría representarse una bitácora de consulta asociada a
una cita, si se guardara en una colección de MongoDB:

```json
{
  "id_cita_referencia": 4,
  "fecha": "2026-08-11T09:30:00",
  "medico": "Dr. Manuel Ríos",
  "notas": "Paciente presenta lunar con bordes irregulares en brazo derecho. Se recomienda biopsia.",
  "sintomas": ["comezón", "cambio de color"],
  "archivos_adjuntos": [
    "foto_lunar_2026-08-11.jpg"
  ],
  "seguimiento": {
    "requiere_cita_control": true,
    "fecha_sugerida": "2026-09-01"
  }
}
```

Aquí se puede ver la diferencia con una tabla relacional: el campo
`sintomas` es una lista de tamaño variable, `archivos_adjuntos` podría no
existir en otros documentos, y `seguimiento` es un objeto anidado con su
propia estructura. Representar esto en PostgreSQL sería posible, pero
requeriría tablas adicionales o campos poco flexibles; en MongoDB se
adapta de forma natural a cada caso.

---

## Fuentes consultadas

- Documentación oficial de MongoDB: https://www.mongodb.com/docs/manual/core/document/
- Documentación oficial de MongoDB sobre colecciones: https://www.mongodb.com/docs/manual/core/databases-and-collections/

**Declaración de uso de IA:** Esta sección se elaboró con apoyo de una
IA (Claude, de Anthropic) como guía para estructurar y redactar las
respuestas, a partir de los conceptos investigados en las fuentes
citadas. El contenido fue revisado y comprendido por el alumno antes de
la entrega.
