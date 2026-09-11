<?php
declare(strict_types=1);

$configFile = __DIR__ . '/config.php';
if (!is_file($configFile)) {
    header('Location: install.php');
    exit;
}

$config = require $configFile;
if (!is_array($config) || trim((string) ($config['db_pass'] ?? '')) === '') {
    header('Location: /install.php');
    exit;
}
$lifetime = 60 * 60 * 24 * 30;
$cookiePath = rtrim((string) ($config['base_path'] ?? ''), '/') ?: '/';
if ($cookiePath === '' || $cookiePath[0] !== '/') {
    $cookiePath = '/' . ltrim($cookiePath, '/');
}
$sessionDir = dirname(__DIR__) . '/storage/sessions';
if (!is_dir($sessionDir)) {
    @mkdir($sessionDir, 0775, true);
}
if (is_dir($sessionDir) && is_writable($sessionDir)) {
    session_save_path($sessionDir);
}
$secure = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off')
    || (($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https');
session_name('vm_sess');
session_set_cookie_params([
    'lifetime' => $lifetime,
    'path' => $cookiePath,
    'secure' => $secure,
    'httponly' => true,
    'samesite' => 'Lax',
]);
ini_set('session.gc_maxlifetime', (string) $lifetime);
ini_set('session.cookie_lifetime', (string) $lifetime);
session_start();
if (!empty($_SESSION['uid'])) {
    setcookie(session_name(), session_id(), [
        'expires' => time() + $lifetime,
        'path' => $cookiePath,
        'secure' => $secure,
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
}

require __DIR__ . '/db.php';
require __DIR__ . '/helpers.php';
require __DIR__ . '/auth.php';
require __DIR__ . '/youtube.php';
require __DIR__ . '/setup.php';

function db(): PDO
{
    static $pdo;
    if (!$pdo) {
        $pdo = vm_pdo($GLOBALS['vm_config']);
    }
    return $pdo;
}

$GLOBALS['vm_config'] = $config;
$GLOBALS['vm_base'] = rtrim((string) ($config['base_path'] ?? ''), '/');
$GLOBALS['vm_site'] = rtrim((string) ($config['site_url'] ?? 'https://valormusical.pt'), '/');

try {
    vm_ensure_installed(db(), $config);
    $GLOBALS['vm_settings'] = vm_load_settings(db());
} catch (Throwable $e) {
    http_response_code(500);
    header('Content-Type: text/plain; charset=utf-8');
    echo "Não foi possível ligar à MySQL.\n\n" . $e->getMessage();
    exit;
}

function page_head(string $title, string $description, string $path = '/', ?string $image = null, string $type = 'website'): void
{
    $site = 'Valor Musical';
    $full = ($title === $site || str_contains($title, $site)) ? $title : $title . ' · ' . $site;
    $desc = mb_substr(trim(preg_replace('/\s+/', ' ', strip_tags($description)) ?? ''), 0, 200);
    $url = abs_url($path);
    $img = abs_url($image ?: '/og.jpg');
    $GLOBALS['vm_head'] = compact('full', 'desc', 'url', 'img', 'type');
}
