#!/usr/bin/env bash
# Idempotent repository bootstrap for the Cloud Agent environment.
# Installs the PHP 8.3 + MariaDB runtime this site targets on Hostinger, then
# prepares local dev state. Runs after checkout; safe to run repeatedly.
# No long-running servers here — those belong in start.sh.
set -euo pipefail

cd "$(dirname "$0")/.."

# 1. System runtime: PHP 8.3 (+ extensions the app uses) and MariaDB.
#    Idempotent — apt is a no-op when the packages are already installed.
if ! dpkg -s php8.3-cli mariadb-server >/dev/null 2>&1; then
    echo "install: installing PHP 8.3 + MariaDB"
    sudo apt-get update -qq
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
        php8.3-cli php8.3-mysql php8.3-mbstring php8.3-xml php8.3-curl \
        mariadb-server mariadb-client
else
    echo "install: PHP 8.3 + MariaDB already installed"
fi

# 2. PDO/mysqli treat host "localhost" as a socket connection (as app/config.php
#    does), so point the default socket at the path MariaDB uses at runtime.
SOCK_INI="/etc/php/8.3/cli/conf.d/99-vm-mysql-socket.ini"
if [ ! -f "$SOCK_INI" ]; then
    printf 'pdo_mysql.default_socket=/run/mysqld/mysqld.sock\nmysqli.default_socket=/run/mysqld/mysqld.sock\n' \
        | sudo tee "$SOCK_INI" >/dev/null
fi

# 3. Runtime-writable directories the app expects (kept out of git via .gitignore).
mkdir -p storage/sessions storage/cache uploads
[ -f storage/sessions/index.html ] || : > storage/sessions/index.html
[ -f uploads/.gitkeep ] || : > uploads/.gitkeep

# 4. app/config.php is intentionally not committed. Generate a local dev config
#    matching the local MariaDB provisioned by start.sh. The password is a
#    throwaway local-only credential; production config lives on the Hostinger server.
if [ ! -f app/config.php ]; then
    cat > app/config.php <<'PHP'
<?php
/** Local Cloud Agent dev config. Gitignored — do not commit. */
return [
    'db_host' => 'localhost',
    'db_port' => '3306',
    'db_name' => 'u606928148_valormusical',
    'db_user' => 'u606928148_valormusical',
    'db_pass' => 'valormusical_dev',
    'site_url' => 'http://localhost:8000',
    'base_path' => '',
    'admin_email' => 'contacto@valormusical.pt',
    'admin_name' => 'Filipe Hanssen',
];
PHP
    echo "install: created app/config.php for local dev"
else
    echo "install: app/config.php already present, leaving as-is"
fi

php -v
echo "install: done"
