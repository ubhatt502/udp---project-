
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
        "message" => "Use POST to delete an account."
    ]);
    exit;
}

try {
    $admin = authenticateAdmin($pdo);
    $data = json_decode(file_get_contents("php://input"), true);

    $id = is_array($data)
        ? filter_var($data["id"] ?? null, FILTER_VALIDATE_INT)
        : false;

    if (!$id || $id < 1) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "A valid account ID is required."
        ]);
        exit;
    }

    $pdo->beginTransaction();

    $check = $pdo->prepare(
        "SELECT id FROM users
         WHERE id = ?
           AND university = ?
           AND role IN ('student', 'professor')
         LIMIT 1"
    );
    $check->execute([$id, $admin["university"]]);

    if (!$check->fetch()) {
        $pdo->rollBack();

        http_response_code(404);
        echo json_encode([
            "success" => false,
            "message" => "Account not found in your university."
        ]);
        exit;
    }

    $tokens = $pdo->prepare(
        "DELETE FROM user_tokens WHERE user_id = ?"
    );
    $tokens->execute([$id]);

    $delete = $pdo->prepare(
        "DELETE FROM users
         WHERE id = ?
           AND university = ?
           AND role IN ('student', 'professor')"
    );
    $delete->execute([$id, $admin["university"]]);

    if ($delete->rowCount() !== 1) {
        throw new RuntimeException("Account could not be deleted.");
    }

    $pdo->commit();

    echo json_encode([
        "success" => true,
        "message" => "Account deleted successfully."
    ]);
} catch (Throwable $e) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    if (!$e instanceof PDOException) {
        error_log("CampusHub delete user error: " . $e->getMessage());
    } else {
        error_log("CampusHub delete user database error: " . $e->getMessage());
    }

    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Unable to delete the account."
    ]);
}
?>
