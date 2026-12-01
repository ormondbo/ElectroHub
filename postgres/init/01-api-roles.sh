#!/usr/bin/env bash
set -Eeuo pipefail

: "${POSTGRES_USER:?POSTGRES_USER is required}"
: "${POSTGRES_DB:?POSTGRES_DB is required}"

: "${MAIN_POSTGRES_DB:?MAIN_POSTGRES_DB is required}"

: "${MAIN_SERVER_POSTGRES_USER:?MAIN_SERVER_POSTGRES_USER is required}"
: "${MAIN_SERVER_POSTGRES_PASSWORD:?MAIN_SERVER_POSTGRES_PASSWORD is required}"

: "${MAIN_MIGRATOR_POSTGRES_USER:?MAIN_MIGRATOR_POSTGRES_USER is required}"
: "${MAIN_MIGRATOR_POSTGRES_PASSWORD:?MAIN_MIGRATOR_POSTGRES_PASSWORD is required}"

psql \
    --username "$POSTGRES_USER" \
    --dbname "$POSTGRES_DB" \
    --set ON_ERROR_STOP=1 \
    --set db_name="$MAIN_POSTGRES_DB" \
    --set server_user="$MAIN_SERVER_POSTGRES_USER" \
    --set server_password="$MAIN_SERVER_POSTGRES_PASSWORD" \
    --set migrator_user="$MAIN_MIGRATOR_POSTGRES_USER" \
    --set migrator_password="$MAIN_MIGRATOR_POSTGRES_PASSWORD" <<'SQL'

SELECT format('CREATE DATABASE %I
    OWNER %I',
    :'db_name',
    current_user
)
WHERE NOT EXISTS (
    SELECT FROM pg_database WHERE datname = :'db_name'
)\gexec

SELECT format('CREATE ROLE %I 
    LOGIN
    PASSWORD %L', 
        :'server_user',
        :'server_password'
)
WHERE NOT EXISTS (
    SELECT FROM pg_roles WHERE rolname = :'server_user'
)\gexec

SELECT format('CREATE ROLE %I 
    LOGIN
    PASSWORD %L', 
        :'migrator_user',
        :'migrator_password'
)
WHERE NOT EXISTS (
    SELECT FROM pg_roles WHERE rolname = :'migrator_user'
)\gexec

GRANT CONNECT ON DATABASE :"db_name" TO :"server_user";
GRANT CONNECT ON DATABASE :"db_name" TO :"migrator_user";

\connect :db_name

GRANT USAGE ON SCHEMA public TO :"server_user";

GRANT SELECT, INSERT, UPDATE, DELETE
    ON ALL TABLES IN SCHEMA public TO :"server_user";
GRANT USAGE, SELECT, UPDATE
    ON ALL SEQUENCES IN SCHEMA public TO :"server_user";


GRANT USAGE, CREATE ON SCHEMA public TO :"migrator_user";

ALTER DEFAULT PRIVILEGES
    FOR ROLE :"migrator_user"
    IN SCHEMA public
    GRANT SELECT, INSERT, UPDATE, DELETE
    ON TABLES TO :"server_user";
ALTER DEFAULT PRIVILEGES
    FOR ROLE :"migrator_user"
    IN SCHEMA public
    GRANT USAGE, SELECT, UPDATE
    ON SEQUENCES TO :"server_user";
SQL