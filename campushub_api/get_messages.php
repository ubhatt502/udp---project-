<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(204);
    exit;
}

require_once "auth.php";

$user = authenticateUser($pdo);

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Use GET to retrieve messages."
    ]);
    exit;
}

$otherUserId = filter_var(
    $_GET["user_id"] ?? null,
    FILTER_VALIDATE_INT
);

if (!$otherUserId || $otherUserId === (int)$user["id"]) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Please provide a valid other user ID."
    ]);
    exit;
}

try {
    $myId = (int)$user["id"];
    $user1Id = min($myId, $otherUserId);
    $user2Id = max($myId, $otherUserId);

    // Find the other user.
    $stmt = $pdo->prepare(
        "SELECT id, role, university
         FROM users
         WHERE id = ?
         LIMIT 1"
    );
    $stmt->execute([$otherUserId]);
    $otherUser = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$otherUser) {
        http_response_code(404);
        echo json_encode([
            "success" => false,
            "message" => "User not found."
        ]);
        exit;
    }

    // Verify the permitted role combination.
    $myRole = strtolower($user["role"]);
    $otherRole = strtolower($otherUser["role"]);

    $allowed =
        ($myRole === "student" &&
            in_array($otherRole, ["student", "professor"], true))
        ||
        ($myRole === "professor" &&
            $otherRole === "student");

    if (!$allowed) {
        http_response_code(403);
        echo json_encode([
            "success" => false,
            "message" => "Chat is not allowed between these roles."
        ]);
        exit;
    }

    $sameUniversity =
        trim((string)$user["university"]) !== "" &&
        $user["university"] === $otherUser["university"];

    // Check whether a conversation has been approved/created.
    $stmt = $pdo->prepare(
        "SELECT id
         FROM chat_conversations
         WHERE user1_id = ? AND user2_id = ?
         LIMIT 1"
    );
    $stmt->execute([$user1Id, $user2Id]);
    $conversation = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$sameUniversity && !$conversation) {
        http_response_code(403);
        echo json_encode([
            "success" => false,
            "requires_confirmation" => true,
            "message" =>
                "This person belongs to a different university. Start a conversation first."
        ]);
        exit;
    }

    // Retrieve messages in both directions.
    $stmt = $pdo->prepare(
        "SELECT id, sender_id, receiver_id, message, created_at
         FROM chat_messages
         WHERE (
             (sender_id = ? AND receiver_id = ?)
             OR
             (sender_id = ? AND receiver_id = ?)
         )
         ORDER BY id ASC
         LIMIT 500"
    );

    $stmt->execute([
        $myId,
        $otherUserId,
        $otherUserId,
        $myId
    ]);

    echo json_encode([
        "success" => true,
        "messages" => $stmt->fetchAll(PDO::FETCH_ASSOC)
    ]);

} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Could not retrieve chat messages."
    ]);
}
?>