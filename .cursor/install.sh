#!/usr/bin/env bash
# Idempotent repository bootstrap for the Cloud Agent environment.
# Runs after the repo is checked out. No dev servers or daemons here.
set -euo pipefail

cd "$(dirname "$0")/.."

# Runtime-writable directories the app expects (kept out of git via .gitignore).
mkdir -p storage/sessions storage/cache uploads
[ -f storage/sessions/index.html ] || : > storage/sessions/index.html
[ -f uploads/.gitkeep ] || : > uploads/.gitkeep

# app/config.php is intentionally not committed. Generate a local dev config that
# matches the local MariaDB provisioned by start.sh. The password is a throwaway
# local-only credential; the real production config lives on the Hostinger server.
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
