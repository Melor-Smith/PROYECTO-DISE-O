-- =====================================================================
-- BOTICA BRISAS - Preparar la base antes de restaurar el respaldo
-- Requiere PostgreSQL 18.
-- Ejecutar en pgAdmin (Query Tool) conectado a la base botica_brisas,
-- recién creada y vacía, ANTES de restaurar botica_brisas.backup.
-- Crea los roles que usa la base (no van dentro del respaldo) y fija la
-- zona horaria de Lima, que usan el cierre de mes y las vistas.
-- =====================================================================

DO $$
BEGIN
  IF current_setting('server_version_num')::int < 180000 THEN
    RAISE EXCEPTION 'Este respaldo necesita PostgreSQL 18; el servidor es %', version();
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_dueno') THEN
    CREATE ROLE rol_dueno NOLOGIN;           -- Administrador
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_recepcionista') THEN
    CREATE ROLE rol_recepcionista NOLOGIN;   -- Técnico
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_web') THEN
    CREATE ROLE app_web LOGIN NOINHERIT PASSWORD 'cambiar_esta_clave';
  END IF;
END $$;

GRANT rol_dueno, rol_recepcionista TO app_web;

DO $$
BEGIN
  EXECUTE format('ALTER DATABASE %I SET timezone TO %L', current_database(), 'America/Lima');
END $$;
