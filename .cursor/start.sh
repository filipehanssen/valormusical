#!/usr/bin/env bash
# Per-boot startup: bring up local MariaDB, provision the app database, and serve
# the site. Idempotent; safe to run on every boot. Runtime deps (PHP 8.3 +
# MariaDB) are provided by the environment's base snapshot.
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

DB_NAME="u606928148_valormusical"
DB_USER="u606928148_valormusical"
DB_PASS="valormusical_dev"
SOCK="/run/mysqld/mysqld.sock"

# PDO/mysqli treat host "localhost" as a socket connection (as app/config.php does).
# Point the default socket at the path MariaDB actually uses (self-heals the base).
SOCK_INI="/etc/php/8.3/cli/conf.d/99-vm-mysql-socket.ini"
if [ ! -f "$SOCK_INI" ]; then
    printf 'pdo_mysql.default_socket=%s\nmysqli.default_socket=%s\n' "$SOCK" "$SOCK" \
        | sudo tee "$SOCK_INI" >/dev/null
fi

# Runtime socket/pid dir. A base snapshot can leave a stale socket/pid file with
# no live process behind it, which blocks a clean restart — clear them if MariaDB
# is not actually answering.
sudo mkdir -p /run/mysqld
sudo chown -R mysql:mysql /run/mysqld

# Initialize the data directory on first boot only.
if [ ! -d /var/lib/mysql/mysql ]; then
    echo "start: initializing MariaDB data directory"
    sudo mariadb-install-db --user=mysql --datadir=/var/lib/mysql >/dev/null
fi

# Start mariadbd if it is not already running.
if sudo mariadb-admin --socket="$SOCK" ping >/dev/null 2>&1; then
    echo "start: MariaDB already running"
else
    echo "start: clearing stale socket/pid and launching mariadbd"
    sudo rm -f /run/mysqld/mysqld.sock /run/mysqld/mysqld.pid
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

# Serve the site with PHP's built-in server. Run it in the FOREGROUND so this
# command "stays attached" (the shape the boot `start` hook expects for a dev
# server) — keeping the process/session alive so the background MariaDB above
# is not reaped. Probe the actual port first (the app answers 500 until the
# missing source files land, so "answers any HTTP status" means already serving).
http_code="$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8000/ 2>/dev/null || true)"
if [ -n "$http_code" ] && [ "$http_code" != "000" ]; then
    echo "start: php dev server already serving on :8000 (HTTP ${http_code}); nothing to do"
    exit 0
fi
echo "start: serving site on :8000 (foreground)"
exec php -S 0.0.0.0:8000 index.php
