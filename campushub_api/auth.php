
<?php
require_once "db.php";

function authenticateUser(PDO $pdo): array
{
    // Try common ways Apache/PHP provides the Authorization header.
    $header = $_SERVER["HTTP_AUTHORIZATION"]
        ?? $_SERVER["REDIRECT_HTTP_AUTHORIZATION"]
        ?? "";

    if ($header === "" && function_exists("getallheaders")) {
        $headers = getallheaders();

        foreach ($headers as $key => $value) {
            if (strtolower($key) === "authorization") {
                $header = $value;
                break;
            }
        }
    }

    if (!preg_match('/^Bearer\s+([a-f0-9]{64})$/i', trim($header), $matches)) {
        http_response_code(401);
        echo json_encode([
            "success" => false,
            "message" => "Authorization header is missing or malformed."
        ]);
        exit;
    }

    $tokenHash = hash("sha256", $matches[1]);

    $stmt = $pdo->prepare(
        "SELECT u.id, u.full_name, u.user_id, u.email,
                u.role, u.university, u.course, u.semester
         FROM user_tokens t
         JOIN users u ON u.id = t.user_id
         WHERE t.token_hash = ?
           AND t.expires_at > NOW()
         LIMIT 1"
    );

    $stmt->execute([$tokenHash]);
    $user = $stmt->fetch();

    if (!$user) {
        http_response_code(401);
        echo json_encode([
            "success" => false,
            "message" => "Token not found or expired. Please log in again."
        ]);
        exit;
    }

    return $user;
}
