# Botica Brisas – Respaldo de la base de datos

Base de datos de inventario y ventas de la Botica Brisas (versión 5.2).
Curso Diseño de Base de Datos – FIIS, UNAS.

Repositorio del proyecto: https://github.com/Melor-Smith/PROYECTO-DISE-O

**Requisito: PostgreSQL 18** (con pgAdmin 4). El respaldo no se puede restaurar en versiones anteriores.

## Contenido

| Carpeta / archivo | Qué es |
|---|---|
| `00_preparar.sql` | Crea los roles de la base (`rol_dueno`, `rol_recepcionista`, `app_web`) y fija la zona horaria de Lima |
| `botica_brisas.backup` | Respaldo completo: 18 tablas con sus datos, 10 vistas, 18 disparadores, funciones, procedimiento de cierre, permisos y seguridad por filas |
| `../db/` (01 a 08) | Scripts de creación, por si se prefiere armar la base paso a paso |
| `../db/05_pruebas.sql` y `../db/pruebas_informe.sql` | Pruebas de las restricciones, los permisos y los disparadores |

## Restaurar el respaldo en pgAdmin

1. Clic derecho en **Databases** → **Create** → **Database…**. Nombre: `botica_brisas`. Guardar.
2. Clic derecho en `botica_brisas` → **Query Tool**. Abrir `00_preparar.sql` y ejecutarlo (F5).
3. Clic derecho en `botica_brisas` → **Restore…**. En *Format* elegir **Custom or tar**, en *Filename* elegir `botica_brisas.backup` y pulsar **Restore**.
4. Desconectar y volver a conectar la base, para que tome la zona horaria de Lima.

Con `psql` son los mismos pasos:

```
createdb -U postgres botica_brisas
psql -U postgres -d botica_brisas -f 00_preparar.sql
pg_restore -U postgres -d botica_brisas botica_brisas.backup
```

## Comprobar que quedó bien

En el Query Tool de `botica_brisas`:

```sql
SELECT * FROM v_ganancia_anual;   -- 2026: 11 comprobantes, S/ 3 228,50 de ingresos y S/ 939,65 de ganancia
SELECT * FROM v_stock_producto;   -- 10 productos con su stock y su estado
SELECT * FROM v_kardex WHERE codigo_lote = 'PAR500-L2401';
```

Luego se puede ejecutar `pruebas_informe.sql`: son 42 pruebas, cada una dentro de `BEGIN … ROLLBACK`, así que no cambian los datos. Deben salir 29 operaciones rechazadas con su mensaje de error y 13 que funcionan.

## Armar la base con los scripts (otra opción)

Crear la base vacía `botica_brisas`, ejecutar `00_preparar.sql` y luego, en este orden: `01_tablas.sql`, `02_datos.sql`, `03_vistas.sql`, `04_roles.sql`, `06_mejoras.sql`, `07_tecnico.sql` y `08_administradora.sql`. El script `05_pruebas.sql` no forma parte de la carga.

## Cuentas de prueba

Las cuentas son de la aplicación web del sistema (tabla `usuario`; las contraseñas están guardadas con bcrypt). En el respaldo ya funcionan:

| Usuario | Contraseña | Rol |
|---|---|---|
| `administradora` | `Admin#2026` | Administrador (`rol_dueno`) |
| `ltorres` | `Torres#2026` | Técnico (`rol_recepcionista`) |
| `mrios` | `Rios#2026` | Técnico (`rol_recepcionista`) |

El usuario de conexión `app_web` se crea con la contraseña `cambiar_esta_clave`; se cambia con `ALTER ROLE app_web PASSWORD '…';`.
