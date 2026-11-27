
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

// Authenticate the current user.
$user = authenticateUser($pdo);

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Use GET to search users."
    ]);
    exit;
}

$search = trim($_GET["q"] ?? "");

if (strlen($search) < 2) {
    echo json_encode([
        "success" => true,
        "users" => []
    ]);
    exit;
}

try {
    $sql = "SELECT id, full_name, user_id, role, university, course, semester
            FROM users
            WHERE (
                full_name LIKE :name
                OR user_id LIKE :user_id
            )
            AND id != :current_id
            ORDER BY full_name ASC
            LIMIT 20";

    $stmt = $pdo->prepare($sql);
    $term = "%" . $search . "%";

    $stmt->execute([
        ":name" => $term,
        ":user_id" => $term,
        ":current_id" => (int)$user["id"]
    ]);

    echo json_encode([
        "success" => true,
        "users" => $stmt->fetchAll(PDO::FETCH_ASSOC)
    ]);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Could not search users."
    ]);
}
?>
