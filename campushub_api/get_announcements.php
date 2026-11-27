<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(204);
    exit;
}

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Use GET to fetch announcements."
    ]);
    exit;
}

require_once "db.php";
require_once "auth.php";

try {
    $user = authenticateUser($pdo);

    $stmt = $pdo->prepare(
        "SELECT
            a.id,
            a.title,
            a.message,
            a.university,
            a.created_at,
            u.full_name AS professor_name
         FROM announcements a
         JOIN users u ON u.id = a.professor_id
         WHERE a.university = ?
         ORDER BY a.created_at DESC"
    );

    $stmt->execute([$user["university"]]);
    $announcements = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "message" => "Announcements fetched successfully.",
        "announcements" => $announcements
    ]);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Could not fetch announcements. Check the server error log."
    ]);
}
?>
