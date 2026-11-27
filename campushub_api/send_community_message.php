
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
    echo json_encode(["success" => false, "message" => "Use POST."]);
    exit;
}

try {
    $user = authenticateUser($pdo);

    $data = json_decode(file_get_contents("php://input"), true);
    $message = trim($data["message"] ?? "");

    if ($message === "") {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Message cannot be empty."
        ]);
        exit;
    }

    if (empty($user["university"])) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "University is missing from your account."
        ]);
        exit;
    }

    $stmt = $pdo->prepare(
        "INSERT INTO community_messages (sender_id, university, message)
         VALUES (?, ?, ?)"
    );

    $stmt->execute([
        $user["id"],
        $user["university"],
        $message
    ]);

    echo json_encode([
        "success" => true,
        "message" => "Community message sent."
    ]);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Could not send community message."
    ]);
}
?>
