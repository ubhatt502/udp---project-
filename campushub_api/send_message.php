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
        "message" => "Use POST to send a message."
    ]);
    exit;
}

$input = json_decode(file_get_contents("php://input"), true);

if (!is_array($input)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Invalid JSON request."
    ]);
    exit;
}

$senderId = (int)$user["id"];
$receiverId = filter_var(
    $input["receiver_id"] ?? null,
    FILTER_VALIDATE_INT
);
$message = trim($input["message"] ?? "");
$crossUniversityApproved =
    ($input["cross_university_approved"] ?? false) === true;

if (!$receiverId || $receiverId === $senderId) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Invalid receiver."
    ]);
    exit;
}

if ($message === "" || strlen($message) > 20000) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Message cannot be empty or exceed 20000 bytes."
    ]);
    exit;
}

try {
    $stmt = $pdo->prepare(
        "SELECT id, role, university
         FROM users
         WHERE id = ?
         LIMIT 1"
    );
    $stmt->execute([$receiverId]);
    $receiver = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$receiver) {
        http_response_code(404);
        echo json_encode([
            "success" => false,
            "message" => "Receiver not found."
        ]);
        exit;
    }

    $senderRole = strtolower($user["role"]);
    $receiverRole = strtolower($receiver["role"]);

    $allowed =
        ($senderRole === "student" &&
            in_array($receiverRole, ["student", "professor"], true))
        ||
        ($senderRole === "professor" &&
            $receiverRole === "student");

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
        $user["university"] === $receiver["university"];

    // Store each conversation with the smaller user ID first.
    $user1Id = min($senderId, $receiverId);
    $user2Id = max($senderId, $receiverId);

    $pdo->beginTransaction();

    // Check whether this conversation already exists.
    $stmt = $pdo->prepare(
        "SELECT id
         FROM chat_conversations
         WHERE user1_id = ? AND user2_id = ?
         LIMIT 1"
    );
    $stmt->execute([$user1Id, $user2Id]);
    $conversation = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$sameUniversity && !$conversation) {
        $pdo->rollBack();

        if (!$crossUniversityApproved) {
            http_response_code(403);
            echo json_encode([
                "success" => false,
                "requires_confirmation" => true,
                "message" =>
                    "This person belongs to a different university. Do you still want to chat?"
            ]);
            exit;
        }

        // Approval is recorded by creating the conversation.
        $stmt = $pdo->prepare(
            "INSERT INTO chat_conversations
                (user1_id, user2_id, created_by)
             VALUES (?, ?, ?)"
        );
        $stmt->execute([$user1Id, $user2Id, $senderId]);
    } elseif (!$conversation) {
        $stmt = $pdo->prepare(
            "INSERT INTO chat_conversations
                (user1_id, user2_id, created_by)
             VALUES (?, ?, ?)"
        );
        $stmt->execute([$user1Id, $user2Id, $senderId]);
    }

    // Save the message.
    $stmt = $pdo->prepare(
        "INSERT INTO chat_messages
            (sender_id, receiver_id, university, message)
         VALUES (?, ?, ?, ?)"
    );

    // For cross-university messages, use the sender's university.
    $stmt->execute([
        $senderId,
        $receiverId,
        $user["university"],
        $message
    ]);

    $messageId = (int)$pdo->lastInsertId();
    $pdo->commit();

    echo json_encode([
        "success" => true,
        "message" => "Message sent successfully.",
        "message_id" => $messageId
    ]);

} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Could not send message."
    ]);
}
?>