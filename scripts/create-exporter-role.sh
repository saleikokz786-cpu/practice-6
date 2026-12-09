#!/usr/bin/env bash
# Создаёт read-only роль exporter в app-db (Практика 6, шаг 4)
set -euo pipefail
source .env
docker exec -i app-db psql -U "$DB_USER" -d "$DB_NAME" <<SQL
DO \$\$ BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='exporter') THEN
    CREATE ROLE exporter WITH LOGIN PASSWORD '${PG_EXPORTER_PASSWORD}';
  END IF;
END \$\$;
GRANT CONNECT ON DATABASE ${DB_NAME} TO exporter;
GRANT pg_read_all_stats TO exporter;
SQL
