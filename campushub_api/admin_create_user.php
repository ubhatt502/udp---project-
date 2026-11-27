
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
        "message" => "Use POST to create an account."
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

    $fullName = trim($data["full_name"] ?? "");
    $userId = trim($data["user_id"] ?? "");
    $email = trim($data["email"] ?? "");
    $password = $data["password"] ?? "";
    $role = strtolower(trim($data["role"] ?? ""));
    $course = trim($data["course"] ?? "");
    $semester = trim($data["semester"] ?? "");

    if (
        $fullName === "" ||
        $userId === "" ||
        $email === "" ||
        !is_string($password) ||
        $password === ""
    ) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Name, ID, email, and password are required."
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

    if (strlen($password) < 8) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Password must contain at least 8 characters."
        ]);
        exit;
    }

    if (!in_array($role, ["student", "professor"], true)) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Only student and professor accounts can be created."
        ]);
        exit;
    }

    $stmt = $pdo->prepare(
        "INSERT INTO users
         (full_name, user_id, email, password_hash, role,
          university, course, semester)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)"
    );

    $stmt->execute([
        $fullName,
        $userId,
        $email,
        password_hash($password, PASSWORD_DEFAULT),
        $role,
        $admin["university"],
        $course !== "" ? $course : null,
        $semester !== "" ? $semester : null
    ]);

    http_response_code(201);
    echo json_encode([
        "success" => true,
        "message" => "Account created successfully.",
        "id" => (int)$pdo->lastInsertId()
    ]);
} catch (PDOException $e) {
    error_log("CampusHub create user error: " . $e->getMessage());

    if ($e->getCode() === "23000") {
        http_response_code(409);
        echo json_encode([
            "success" => false,
            "message" => "This user ID or email is already registered."
        ]);
    } else {
        http_response_code(500);
        echo json_encode([
            "success" => false,
            "message" => "Unable to create the account."
        ]);
    }
}
?>
