
<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(204);
    exit;
}

require_once "admin_auth.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Use POST to update an account."
    ]);
    exit;
}

try {
    $admin = authenticateAdmin($pdo);
    $data = json_decode(file_get_contents("php://input"), true);

    if (!is_array($data)) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Invalid JSON request."
        ]);
        exit;
    }

    $id = filter_var($data["id"] ?? null, FILTER_VALIDATE_INT);
    $fullName = trim($data["full_name"] ?? "");
    $userId = trim($data["user_id"] ?? "");
    $email = trim($data["email"] ?? "");
    $role = strtolower(trim($data["role"] ?? ""));
    $course = trim($data["course"] ?? "");
    $semester = trim($data["semester"] ?? "");

    if (
        !$id || $id < 1 ||
        $fullName === "" ||
        $userId === "" ||
        $email === ""
    ) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "ID, name, user ID, and email are required."
        ]);
        exit;
    }

    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Enter a valid email address."
        ]);
        exit;
    }

    if (!in_array($role, ["student", "professor"], true)) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Only student and professor roles are allowed."
        ]);
        exit;
    }

    // Confirm the target account belongs to this admin's university.
    $check = $pdo->prepare(
        "SELECT id FROM users
         WHERE id = ?
           AND university = ?
           AND role IN ('student', 'professor')
         LIMIT 1"
    );
    $check->execute([$id, $admin["university"]]);

    if (!$check->fetch()) {
        http_response_code(404);
        echo json_encode([
            "success" => false,
            "message" => "Account not found in your university."
        ]);
        exit;
    }

    $stmt = $pdo->prepare(
        "UPDATE users
         SET full_name = ?,
             user_id = ?,
             email = ?,
             role = ?,
             course = ?,
             semester = ?
         WHERE id = ?
           AND university = ?
           AND role IN ('student', 'professor')"
    );

    $stmt->execute([
        $fullName,
        $userId,
        $email,
        $role,
        $course !== "" ? $course : null,
        $semester !== "" ? $semester : null,
        $id,
        $admin["university"]
    ]);

    echo json_encode([
        "success" => true,
        "message" => "Account updated successfully."
    ]);
} catch (PDOException $e) {
    error_log("CampusHub update user error: " . $e->getMessage());

    if ($e->getCode() === "23000") {
        http_response_code(409);
        echo json_encode([
            "success" => false,
            "message" => "This user ID or email is already in use."
        ]);
    } else {
        http_response_code(500);
        echo json_encode([
            "success" => false,
            "message" => "Unable to update the account."
        ]);
    }
}
?>
