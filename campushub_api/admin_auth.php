
<?php

require_once "auth.php";

function authenticateAdmin(PDO $pdo): array
{
    // Validate the Bearer token using your existing authentication.
    $admin = authenticateUser($pdo);

    // Only administrators may use admin APIs.
    if (($admin["role"] ?? "") !== "admin") {
        http_response_code(403);

        echo json_encode([
            "success" => false,
            "message" => "Access denied. Administrator permission required."
        ]);

        exit;
    }

    return $admin;
}
