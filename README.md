# docker-postgres

Extension of the official PostgreSQL with support for script execution on every startup

    docker pull ghcr.io/t7tran/postgres:18.7.1

All scripts mounted under `/docker-entrypoint-initdb.d/` are always executed on every startup.
