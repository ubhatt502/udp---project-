
<?php
require_once "auth.php";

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
    echo json_encode(["success" => false, "message" => "Use GET."]);
    exit;
}

try {
    $user = authenticateUser($pdo);

    if (empty($user["university"])) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "University is missing from your account."
        ]);
        exit;
    }

    $stmt = $pdo->prepare(
        "SELECT
            cm.id,
            cm.sender_id,
            cm.message,
            cm.created_at,
            u.full_name AS sender_name,
            u.role AS sender_role
         FROM community_messages cm
         JOIN users u ON u.id = cm.sender_id
         WHERE cm.university = ?
         ORDER BY cm.id DESC
         LIMIT 100"
    );

    $stmt->execute([$user["university"]]);
    $messages = array_reverse($stmt->fetchAll(PDO::FETCH_ASSOC));

    echo json_encode([
        "success" => true,
        "messages" => $messages
    ]);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Could not load community messages."
    ]);
}
?>
