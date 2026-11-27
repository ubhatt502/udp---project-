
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
        "message" => "Use POST to log in."
    ]);
    exit;
}

$data = json_decode(file_get_contents("php://input"), true);

if (!is_array($data)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Invalid JSON request body."
    ]);
    exit;
}

$email = trim($data["email"] ?? "");
$password = $data["password"] ?? "";

if (
    $email === "" ||
    !filter_var($email, FILTER_VALIDATE_EMAIL) ||
    !is_string($password) ||
    $password === ""
) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Enter a valid email and password."
    ]);
    exit;
}

try {
    // Find the account using its email.
    $stmt = $pdo->prepare(
        "SELECT id, full_name, user_id, email, password_hash,
                role, university, course, semester
         FROM users
         WHERE email = ?
         LIMIT 1"
    );

    $stmt->execute([$email]);
    $user = $stmt->fetch();

    // Verify the password against its stored hash.
    if (
        !$user ||
        !password_verify($password, $user["password_hash"])
    ) {
        http_response_code(401);
        echo json_encode([
            "success" => false,
            "message" => "Invalid email or password."
        ]);
        exit;
    }

    // Remove the password hash from the response.
    unset($user["password_hash"]);

    // Generate a secure, unpredictable authentication token.
    $token = bin2hex(random_bytes(32));

    // Store only the SHA-256 hash of the token.
    $tokenHash = hash("sha256", $token);

    // Set token expiration to 7 days from now.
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

    // Return the token and account information.
    echo json_encode([
        "success" => true,
        "message" => "Login successful.",
        "token" => $token,
        "expires_at" => $expiresAt,
        "user" => $user
    ]);

} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Login failed. Please try again."
    ]);

} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "An unexpected error occurred."
    ]);
}
