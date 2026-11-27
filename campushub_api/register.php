
<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(204);
    exit;
}

require_once "db.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Use POST to register."
    ]);
    exit;
}

$data = json_decode(file_get_contents("php://input"), true);

if (!is_array($data)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Invalid request data."
    ]);
    exit;
}

$fullName = trim($data["full_name"] ?? "");
$userId = trim($data["user_id"] ?? "");
$email = trim($data["email"] ?? "");
$password = $data["password"] ?? "";
$university = trim($data["university"] ?? "");
$course = trim($data["course"] ?? "");
$semester = trim($data["semester"] ?? "");

if (
    $fullName === "" ||
    $userId === "" ||
    !filter_var($email, FILTER_VALIDATE_EMAIL) ||
    !is_string($password) ||
    strlen($password) < 8 ||
    $university === "" ||
    $course === "" ||
    $semester === ""
) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Please enter all required details. Password must be at least 8 characters."
    ]);
    exit;
}

try {
    // Reject an already-registered enrollment number or email.
    $check = $pdo->prepare(
        "SELECT id FROM users WHERE user_id = ? OR email = ? LIMIT 1"
    );
    $check->execute([$userId, $email]);

    if ($check->fetch()) {
        http_response_code(409);
        echo json_encode([
            "success" => false,
            "message" => "This enrollment number or email is already registered. Please log in."
        ]);
        exit;
    }

    $passwordHash = password_hash($password, PASSWORD_DEFAULT);

    // Public signup always creates a student account.
    $stmt = $pdo->prepare(
        "INSERT INTO users
        (full_name, user_id, email, password_hash, role, university, course, semester)
        VALUES (?, ?, ?, ?, 'student', ?, ?, ?)"
    );

    $stmt->execute([
        $fullName,
        $userId,
        $email,
        $passwordHash,
        $university,
        $course,
        $semester
    ]);

    http_response_code(201);
    echo json_encode([
        "success" => true,
        "message" => "Student account created successfully. You can now log in."
    ]);

} catch (PDOException $e) {
    // A database UNIQUE constraint can also reject duplicate registrations.
    if ($e->getCode() === "23000") {
        http_response_code(409);
        echo json_encode([
            "success" => false,
            "message" => "This enrollment number or email is already registered. Please log in."
        ]);
    } else {
        http_response_code(500);
        echo json_encode([
            "success" => false,
            "message" => "Registration failed. Please try again."
        ]);
    }
}
?>
