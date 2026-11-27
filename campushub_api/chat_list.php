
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
        "message" => "Use GET to load chats."
    ]);
    exit;
}

try {
    $myId = (int)$user["id"];

    $sql = "
        SELECT
            other.id AS user_id,
            other.full_name,
            other.role,
            other.university,
            other.user_id AS enrollment_id,
            latest.message AS last_message,
            latest.created_at AS last_message_time,
            latest.sender_id AS last_sender_id
        FROM chat_conversations c
        JOIN users other
            ON other.id = CASE
                WHEN c.user1_id = :my_id THEN c.user2_id
                ELSE c.user1_id
            END
        LEFT JOIN chat_messages latest
            ON latest.id = (
                SELECT m.id
                FROM chat_messages m
                WHERE
                    (m.sender_id = :my_id2 AND m.receiver_id = other.id)
                    OR
                    (m.sender_id = other.id AND m.receiver_id = :my_id3)
                ORDER BY m.id DESC
                LIMIT 1
            )
        WHERE c.user1_id = :my_id4
           OR c.user2_id = :my_id5
        ORDER BY
            latest.id DESC,
            c.id DESC
    ";

    $stmt = $pdo->prepare($sql);
    $stmt->execute([
        ":my_id" => $myId,
        ":my_id2" => $myId,
        ":my_id3" => $myId,
        ":my_id4" => $myId,
        ":my_id5" => $myId
    ]);

    echo json_encode([
        "success" => true,
        "chats" => $stmt->fetchAll(PDO::FETCH_ASSOC)
    ]);

} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Could not load chat list."
    ]);
}
?>