
<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(204);
    exit;
}

require_once "auth.php";

$user = authenticateUser($pdo);

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Use POST to start a conversation."
    ]);
    exit;
}

$data = json_decode(file_get_contents("php://input"), true);

$receiverId = isset($data["receiver_id"])
    ? (int)$data["receiver_id"]
    : 0;

$approved = isset($data["cross_university_approved"])
    && $data["cross_university_approved"] === true;

if ($receiverId <= 0 || $receiverId === (int)$user["id"]) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Invalid recipient."
    ]);
    exit;
}

try {
    $myId = (int)$user["id"];

    $stmt = $pdo->prepare(
        "SELECT id, role, university
         FROM users
         WHERE id = ?"
    );
    $stmt->execute([$receiverId]);
    $receiver = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$receiver) {
        http_response_code(404);
        echo json_encode([
            "success" => false,
            "message" => "User not found."
        ]);
        exit;
    }

    $myRole = strtolower(trim($user["role"] ?? ""));
    $receiverRole = strtolower(trim($receiver["role"] ?? ""));

    $allowed =
        ($myRole === "student" &&
            in_array($receiverRole, ["student", "professor"], true))
        ||
        ($myRole === "professor" &&
            $receiverRole === "student");

    if (!$allowed) {
        http_response_code(403);
        echo json_encode([
            "success" => false,
            "message" => "Chatting between these roles is not allowed."
        ]);
        exit;
    }

    $myUniversity = trim($user["university"] ?? "");
    $theirUniversity = trim($receiver["university"] ?? "");

    $sameUniversity =
        $myUniversity !== ""
        && $theirUniversity !== ""
        && strcasecmp($myUniversity, $theirUniversity) === 0;

    $user1Id = min($myId, $receiverId);
    $user2Id = max($myId, $receiverId);

    $check = $pdo->prepare(
        "SELECT id
         FROM chat_conversations
         WHERE user1_id = ? AND user2_id = ?
         LIMIT 1"
    );
    $check->execute([$user1Id, $user2Id]);
    $existingConversation = $check->fetch(PDO::FETCH_ASSOC);

    // Existing conversations do not require confirmation again.
    if ($existingConversation) {
        echo json_encode([
            "success" => true,
            "conversation_exists" => true,
            "message" => "Conversation is ready."
        ]);
        exit;
    }

    // Require explicit approval before creating a cross-university chat.
    if (!$sameUniversity && !$approved) {
        http_response_code(403);
        echo json_encode([
            "success" => false,
            "requires_confirmation" => true,
            "message" =>
                "This person belongs to a different university. Do you still want to chat?"
        ]);
        exit;
    }

    $insert = $pdo->prepare(
        "INSERT INTO chat_conversations
            (user1_id, user2_id, created_by)
         VALUES (?, ?, ?)"
    );
    $insert->execute([$user1Id, $user2Id, $myId]);

    echo json_encode([
        "success" => true,
        "conversation_exists" => false,
        "message" => "Conversation is ready."
    ]);

} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Could not start the conversation."
    ]);
}
?>
