#!/usr/bin/env bash
# Per-boot startup: bring up the local MariaDB service and ensure the app
# database, user, and grants exist. Idempotent and returns once MySQL is ready.
set -euo pipefail

DB_NAME="u606928148_valormusical"
DB_USER="u606928148_valormusical"
DB_PASS="valormusical_dev"
SOCK="/run/mysqld/mysqld.sock"

# Runtime socket/pid dir lives on tmpfs and is recreated every boot.
sudo mkdir -p /run/mysqld
sudo chown -R mysql:mysql /run/mysqld

# Initialize the data directory on first boot only.
if [ ! -d /var/lib/mysql/mysql ]; then
    echo "start: initializing MariaDB data directory"
    sudo mariadb-install-db --user=mysql --datadir=/var/lib/mysql >/dev/null
fi

# Start mariadbd if it is not already running.
if ! sudo mariadb-admin --socket="$SOCK" ping >/dev/null 2>&1; then
    echo "start: launching mariadbd"
    sudo -b mariadbd-safe --datadir=/var/lib/mysql >/tmp/mariadb.boot.log 2>&1
fi

# Wait for the socket to accept connections.
for i in $(seq 1 30); do
    if sudo mariadb-admin --socket="$SOCK" ping >/dev/null 2>&1; then
        break
    fi
    sleep 1
    if [ "$i" -eq 30 ]; then
        echo "start: MariaDB did not become ready in time" >&2
        cat /tmp/mariadb.boot.log >&2 || true
        exit 1
    fi
done

# Provision database, user, and grants (idempotent).
sudo mariadb --socket="$SOCK" <<SQL
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
ALTER USER '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
SQL

echo "start: MariaDB ready, database '${DB_NAME}' provisioned"
