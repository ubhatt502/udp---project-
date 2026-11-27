<?php
require_once "auth.php";

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(204);
    exit;
}

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Use POST to create announcements."
    ]);
    exit;
}

$user = authenticateUser($pdo);

if ($user["role"] !== "professor") {
    http_response_code(403);
    echo json_encode([
        "success" => false,
        "message" => "Only professors can publish announcements."
    ]);
    exit;
}

$data = json_decode(file_get_contents("php://input"), true);

$title = trim($data["title"] ?? "");
$message = trim($data["message"] ?? "");

if ($title === "" || $message === "") {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Title and message are required."
    ]);
    exit;
}

if (empty($user["university"])) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Your account has no university assigned."
    ]);
    exit;
}

$stmt = $pdo->prepare(
    "INSERT INTO announcements
        (professor_id, university, title, message, created_at)
     VALUES (?, ?, ?, ?, NOW())"
);

$stmt->execute([
    $user["id"],
    $user["university"],
    $title,
    $message
]);

http_response_code(201);

echo json_encode([
    "success" => true,
    "message" => "Announcement published successfully."
]);
?>