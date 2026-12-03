<?php
declare(strict_types=1);
header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-store');
$estados = [];
foreach (['MariaDB' => 'mysql:unix_socket=/run/mysqld/mysqld.sock;dbname=crb_demo',
          'PostgreSQL' => 'pgsql:host=/var/run/postgresql;dbname=crb_demo'] as $nombre => $dsn) {
    try {
        $db = new PDO($dsn, 'www-data', null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
        $estados[$nombre] = $db->query('SELECT valor FROM crb_estado WHERE id = 1')->fetchColumn() === 'listo';
    } catch (PDOException $error) {
        $estados[$nombre] = false;
    }
}
if (in_array(false, $estados, true)) { http_response_code(503); }
?>
<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Entorno web · CRB SecureOS</title>
<style>body{margin:8vh auto;padding:1rem;max-width:46rem;background:#101d28;color:#edf5f4;font:1.1rem/1.6 system-ui}h1{font-size:2.2rem;color:#83d9bc}table{border-collapse:collapse;width:100%}td,th{padding:.6rem;text-align:left;border-bottom:1px solid #496371}a{color:#a5e3d1}</style>
<main><h1>Entorno web de CRB SecureOS</h1><p>PHP <?= htmlspecialchars(PHP_VERSION) ?> consulta las dos bases de datos locales al abrir esta página.</p>
<table><thead><tr><th>Motor</th><th>Consulta de prueba</th></tr></thead><tbody>
<?php foreach ($estados as $nombre => $ok): ?><tr><td><?= $nombre ?></td><td><?= $ok ? 'Correcta' : 'Pendiente' ?></td></tr><?php endforeach; ?>
</tbody></table><p><a href="/phpmyadmin/">Abrir phpMyAdmin</a></p></main></html>
