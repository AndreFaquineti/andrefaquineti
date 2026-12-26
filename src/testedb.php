<?php
// test_db.php
header('Content-Type: text/plain');

$host = '100.117.221.66';
$port = 3306;

// 1. Testa a conectividade TCP básica (equivalente ao nc)
echo "Testando conexão TCP em $host:$port...\n";
$fp = @fsockopen($host, $port, $errno, $errstr, 5); // timeout de 5 segundos
if (!$fp) {
    echo "FALHA: $errstr ($errno)\n";
    echo "Isso indica que o túnel (Tailscale/socat) não está funcionando ou o MySQL não está acessível.\n";
} else {
    echo "SUCESSO: Porta $port está aberta e aceitando conexões.\n";
    fclose($fp);
}

// 2. Tenta conectar ao MySQL com as credenciais do seu app
echo "\nTentando conectar ao MySQL como 'render_user'...\n";
$user = 'render_user';
$pass = 'SUA_SENHA_AQUI'; // Substitua pela senha real
$db = 'meadowdb';

try {
    $pdo = new PDO('mysql:host=100.117.221.66;port=3306;dbname=meadowdb;charset=utf8mb4', 'render_user', 'SUA_SENHA');
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    echo "Conexão PDO bem-sucedida!";
} catch (PDOException $e) {
    echo "Falha na conexão PDO: " . $e->getMessage();
}