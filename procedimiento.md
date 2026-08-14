# Respaldo y restauración — Base `proyecto_final_bd`

## 1. Objetivo
Documentar el proceso para generar un respaldo (backup) de la base de datos
`proyecto_final_bd` con `pg_dump`, y restaurarlo en una base distinta
(`proyecto_final_bd_restaurada`) usando `pg_restore`, comprobando que la
información llega completa e íntegra.

**Entorno:** Windows 10/11, PostgreSQL 17, comandos ejecutados desde la
terminal CMD en la carpeta `C:\Program Files\PostgreSQL\17\bin`.

## 2. Generar el respaldo

Se utilizó el formato **custom** (`-F c`), que es comprimido y permite
restauración selectiva (por tabla, por ejemplo), a diferencia del formato
plano (`.sql`). El archivo de salida se guardó en la carpeta de Documentos
del usuario, ya que la carpeta `bin` de PostgreSQL no permite escritura
directa por permisos de Windows.

```bat
cd "C:\Program Files\PostgreSQL\17\bin"
pg_dump -U postgres -d proyecto_final_bd -F c -f "C:\Users\gusta\Documents\proyecto_final_bd.dump"
```

**Resultado:** el comando pidió la contraseña del usuario `postgres` y
terminó sin mensajes de error, lo cual indica que el respaldo se generó
correctamente. Se confirmó revisando el archivo con:

```bat
dir "C:\Users\gusta\Documents\proyecto_final_bd.dump"
```

![Ejecución de pg_dump en CMD](../evidencias/01_pg_dump_ejecutado.png)
![Archivo .dump generado](../evidencias/02_archivo_dump_generado.png)

## 3. Crear la base destino

Se creó una base de datos vacía y distinta a la original, para comprobar
que el respaldo es autosuficiente. Esto se hizo desde `psql`:

```sql
CREATE DATABASE proyecto_final_bd_restaurada;
\c proyecto_final_bd_restaurada
```

## 4. Restaurar el respaldo

De vuelta en la terminal CMD (no dentro de `psql`, ya que `pg_restore` es
un programa de línea de comandos independiente):

```bat
pg_restore -U postgres -d proyecto_final_bd_restaurada "C:\Users\gusta\Documents\proyecto_final_bd.dump"
```

**Resultado:** el comando pidió la contraseña y terminó sin mensajes de
error.

![Ejecución de pg_restore en CMD](../evidencias/03_pg_restore_ejecutado.png)

## 5. Verificación de la restauración

Se confirmó visualmente en **DBeaver**: al refrescar la conexión, la base
`proyecto_final_bd_restaurada` mostró correctamente las 5 tablas
(`especialidades`, `pacientes`, `medicos`, `citas`, `pagos`) con todos sus
registros, idénticos a los de la base original `proyecto_final_bd`.

![Tablas y datos restaurados en DBeaver](../evidencias/04_dbeaver_tablas_restauradas.png)

| Tabla           | Registros originales | Registros restaurados |
|-----------------|----------------------|------------------------|
| especialidades  | 5                     | 5                      |
| pacientes       | 10                    | 10                     |
| medicos         | 6                     | 6                      |
| citas           | 12                    | 12                     |
| pagos           | 8                     | 8                      |
| **Total**       | **41**                | **41**                 |

También puede verificarse por SQL (alternativa a revisar tabla por tabla
en DBeaver):

```sql
SELECT 'especialidades' AS tabla, COUNT(*) FROM especialidades
UNION ALL SELECT 'pacientes', COUNT(*) FROM pacientes
UNION ALL SELECT 'medicos', COUNT(*) FROM medicos
UNION ALL SELECT 'citas', COUNT(*) FROM citas
UNION ALL SELECT 'pagos', COUNT(*) FROM pagos;
```

## 6. Notas

- Se usó el formato `custom` (`-F c`) en lugar de `plain` porque permite
  compresión y restauración más flexible (por ejemplo, con `--table` se
  podría restaurar una sola tabla si fuera necesario).
- Para respaldos en texto plano (más fáciles de leer o versionar en Git)
  se puede usar `pg_dump -U postgres -d proyecto_final_bd -F p -f proyecto_final_bd.sql`,
  pero no es lo más práctico para restaurar bases completas.
- `pg_dump` y `pg_restore` se ejecutan desde la terminal del sistema
  operativo (CMD), no desde dentro de `psql`. `psql` solo se usó para
  crear la base destino con `CREATE DATABASE`.
- El archivo de respaldo se guardó fuera de la carpeta `bin` de
  PostgreSQL, ya que esa carpeta no permite escritura por permisos de
  Windows.
- Ninguna contraseña real fue publicada en el repositorio; la contraseña
  del usuario `postgres` se ingresó de forma interactiva en cada comando
  y no quedó guardada en ningún script.
