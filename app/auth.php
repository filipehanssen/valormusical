<?php
declare(strict_types=1);

function current_user(): ?array
{
    $id = $_SESSION['uid'] ?? null;
    if (!$id) {
        return null;
    }
    $st = db()->prepare('SELECT id, email, name FROM users WHERE id = ? LIMIT 1');
    $st->execute([(int) $id]);
    $row = $st->fetch();
    return $row ?: null;
}

function require_admin(): array
{
    $user = current_user();
    if (!$user) {
        $_SESSION['return'] = $_SERVER['REQUEST_URI'] ?? '/admin';
        redirect('/login');
    }
    return $user;
}

function login_user(int $id): void
{
    session_regenerate_id(true);
    $_SESSION['uid'] = $id;
}

function logout_user(): void
{
    unset($_SESSION['uid']);
    session_regenerate_id(true);
}
