
<?php

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(204);
    exit;
}

require_once "admin_auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Use GET to retrieve users."
    ]);
    exit;
}

try {
    // Validate the token and confirm the caller is an administrator.
    $admin = authenticateAdmin($pdo);

    // Only show student and professor accounts from this admin's university.
    $stmt = $pdo->prepare(
        "SELECT id, full_name, user_id, email, role,
                university, course, semester, created_at
         FROM users
         WHERE university = ?
           AND role IN ('student', 'professor')
         ORDER BY role ASC, full_name ASC"
    );

    $stmt->execute([$admin["university"]]);
    $users = $stmt->fetchAll();

    echo json_encode([
        "success" => true,
        "message" => "Users retrieved successfully.",
        "university" => $admin["university"],
        "total" => count($users),
        "users" => $users
    ]);

} catch (PDOException $e) {
    error_log("CampusHub admin list error: " . $e->getMessage());

    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Unable to retrieve users."
    ]);
}
?>
