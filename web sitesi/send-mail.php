<?php
header('Content-Type: application/json; charset=UTF-8');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['ok' => false, 'error' => 'Yalnızca POST desteklenir']);
    exit;
}

$raw = file_get_contents('php://input');
$data = json_decode($raw, true);
if (!is_array($data)) {
    $data = $_POST;
}

$name  = trim((string)($data['name'] ?? ''));
$phone = trim((string)($data['phone'] ?? ''));
$exam  = trim((string)($data['exam'] ?? ''));
$mode  = trim((string)($data['mode'] ?? ''));
$note  = trim((string)($data['note'] ?? ''));
$type  = trim((string)($data['type'] ?? 'Ön Görüşme Talebi'));

if ($name === '' || $phone === '') {
    http_response_code(400);
    echo json_encode(['ok' => false, 'error' => 'Ad Soyad ve Telefon zorunludur']);
    exit;
}

$to = 'sistem@ibrahimuzuner.com';
$subject = "=?UTF-8?B?" . base64_encode("Sınav Koçun - {$type} ({$name})") . "?=";

$bodyLines = [
    "Yeni form bildirimi (www.sinavkocun.com)",
    "----------------------------------------",
    "Talep Türü : {$type}",
    "Ad Soyad   : {$name}",
    "Telefon    : {$phone}",
    "Hedef Sınav: {$exam}",
];
if ($mode !== '') {
    $bodyLines[] = "Koçluk Türü: {$mode}";
}
if ($note !== '') {
    $bodyLines[] = "Not        : {$note}";
}
$bodyLines[] = "Tarih      : " . date('d.m.Y H:i:s');
$body = implode("\r\n", $bodyLines);

$headers = [
    'MIME-Version: 1.0',
    'Content-Type: text/plain; charset=UTF-8',
    'From: Sınav Koçun Web <noreply@sinavkocun.com>',
    'Reply-To: sistem@ibrahimuzuner.com',
];

$sent = @mail($to, $subject, $body, implode("\r\n", $headers));

if ($sent) {
    echo json_encode(['ok' => true]);
} else {
    http_response_code(500);
    echo json_encode(['ok' => false, 'error' => 'Sunucu mail gönderemedi']);
}
