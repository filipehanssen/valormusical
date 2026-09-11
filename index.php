<?php
declare(strict_types=1);

require __DIR__ . '/app/bootstrap.php';
require __DIR__ . '/app/layout.php';
require __DIR__ . '/app/public-pages.php';
require __DIR__ . '/app/admin-pages.php';

$path = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
$base = rtrim($GLOBALS['vm_base'] ?? '', '/');
if ($base && str_starts_with($path, $base)) {
    $path = substr($path, strlen($base)) ?: '/';
}
$path = '/' . trim($path, '/');
if ($path !== '/') {
    $path = rtrim($path, '/');
}

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

try {
    if ($path === '/') {
        page_home();
        exit;
    }
    if ($path === '/programa') { page_programa(); exit; }
    if ($path === '/sobre') { page_sobre(); exit; }
    if ($path === '/artigos') { page_artigos(); exit; }
    if (preg_match('#^/artigos/([a-z0-9-]+)$#', $path, $m)) { page_artigo($m[1]); exit; }
    if ($path === '/episodios') { page_episodios(); exit; }
    if (preg_match('#^/episodios/([A-Za-z0-9_-]+)$#', $path, $m)) { page_episodio($m[1]); exit; }
    if ($path === '/anunciantes') { page_anunciantes(); exit; }
    if ($path === '/contacto') { page_contacto(); exit; }
    if ($path === '/participar') { page_participar(); exit; }
    if ($path === '/pre-entrevista') { page_ficha(); exit; }
    if ($path === '/convidados') { page_convidados(); exit; }
    if ($path === '/mural-da-fama') { page_mural(); exit; }
    if (preg_match('#^/convidados/([a-z0-9-]+)$#', $path, $m)) { page_convidado($m[1]); exit; }
    if ($path === '/login') { page_login(); exit; }
    if ($path === '/logout') { page_logout(); exit; }
    if ($path === '/admin') { admin_home(); exit; }
    if ($path === '/admin/artigos') { admin_artigos(null); exit; }
    if (preg_match('#^/admin/artigos/(novo|\d+)$#', $path, $m)) { admin_artigos($m[1]); exit; }
    if ($path === '/admin/convidados') { admin_convidados(null); exit; }
    if (preg_match('#^/admin/convidados/(novo|\d+)$#', $path, $m)) { admin_convidados($m[1]); exit; }
    if ($path === '/admin/episodios') { admin_episodios(null); exit; }
    if (preg_match('#^/admin/episodios/(novo|\d+)$#', $path, $m)) { admin_episodios($m[1]); exit; }
    if ($path === '/admin/anunciantes') { admin_anunciantes(null); exit; }
    if (preg_match('#^/admin/anunciantes/(novo|\d+)$#', $path, $m)) { admin_anunciantes($m[1]); exit; }
    if ($path === '/admin/fichas') { admin_fichas(); exit; }
    if ($path === '/admin/paginas') { admin_paginas('sobre'); exit; }
    if ($path === '/admin/paginas/sobre') { admin_paginas('sobre'); exit; }
    if ($path === '/admin/paginas/anunciar') { admin_paginas('anunciar'); exit; }
    if ($path === '/admin/site') { admin_site(); exit; }

    http_response_code(404);
    page_head('Página não encontrada', 'Esta página não existe.', $path);
    layout_start();
    echo '<main class="grid min-h-[50vh] place-items-center px-6 text-center"><div>';
    echo '<p class="text-[11px] tracking-[0.22em] text-primary uppercase">404</p>';
    echo '<h1 class="mt-3 font-display text-5xl tracking-wide">Esta página não existe.</h1>';
    echo '<a class="mt-6 inline-block text-sm text-primary" href="' . e(url('/')) . '">Voltar ao início</a>';
    echo '</div></main>';
    layout_end();
} catch (Throwable $e) {
    http_response_code(500);
    echo '<pre style="padding:2rem;color:#c00">Erro: ' . e($e->getMessage()) . '</pre>';
}
