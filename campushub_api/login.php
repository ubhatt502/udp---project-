
<?php

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

// Handle browser preflight requests.
if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(204);
    exit;
}

require_once "db.php";

// Only POST requests are allowed.
if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Use POST to log in."
    ]);
    exit;
}

// Read the JSON request body.
$data = json_decode(file_get_contents("php://input"), true);

if (!is_array($data)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Invalid JSON request body."
    ]);
    exit;
}

// Accept either "identifier" or the existing "email" field.
// This keeps compatibility with Flutter clients that send email.
$identifier = trim(
    $data["identifier"] ?? $data["email"] ?? ""
);

$password = $data["password"] ?? "";

// Validate input.
if (
    $identifier === "" ||
    strlen($identifier) > 190 ||
    !is_string($password) ||
    $password === ""
) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Enter your email or user ID and password."
    ]);
    exit;
}

try {
    // Search by email if the identifier is a valid email address.
    // Otherwise, search by user ID, such as ADMIN001.
    if (filter_var($identifier, FILTER_VALIDATE_EMAIL)) {
        $stmt = $pdo->prepare(
            "SELECT id, full_name, user_id, email, password_hash,
                    role, university, course, semester
             FROM users
             WHERE email = ?
             LIMIT 1"
        );
    } else {
        $stmt = $pdo->prepare(
            "SELECT id, full_name, user_id, email, password_hash,
                    role, university, course, semester
             FROM users
             WHERE user_id = ?
             LIMIT 1"
        );
    }

    $stmt->execute([$identifier]);
    $user = $stmt->fetch();

    // Verify the supplied password against the stored hash.
    if (
        !$user ||
        !password_verify($password, $user["password_hash"])
    ) {
        http_response_code(401);
        echo json_encode([
            "success" => false,
            "message" => "Invalid login credentials."
        ]);
        exit;
    }

    // Never return the password hash to the client.
    unset($user["password_hash"]);

    // Generate a secure, unpredictable authentication token.
    $token = bin2hex(random_bytes(32));

    // Store only the SHA-256 hash of the token in MySQL.
    $tokenHash = hash("sha256", $token);

    // Token expires after seven days.
    $expiresAt = date(
        "Y-m-d H:i:s",
        time() + (7 * 24 * 60 * 60)
    );

    $tokenStmt = $pdo->prepare(
        "INSERT INTO user_tokens
            (user_id, token_hash, expires_at)
         VALUES (?, ?, ?)"
    );

    $tokenStmt->execute([
        $user["id"],
        $tokenHash,
        $expiresAt
    ]);

    // Return the token and authenticated user details.
    echo json_encode([
        "success" => true,
        "message" => "Login successful.",
        "token" => $token,
        "expires_at" => $expiresAt,
        "user" => $user
    ]);

} catch (PDOException $e) {
    // Avoid exposing database details to clients.
    error_log("CampusHub login database error: " . $e->getMessage());

    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Login failed. Please try again."
    ]);

} catch (Throwable $e) {
    error_log("CampusHub login error: " . $e->getMessage());

    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "An unexpected error occurred."
    ]);
}
?>
