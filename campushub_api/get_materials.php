<?php
require_once "auth.php";

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(204);
    exit;
}

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Use GET to fetch study materials."
    ]);
    exit;
}

$user = authenticateUser($pdo);

try {
    
$stmt = $pdo->prepare(
    "SELECT
        id,
        professor_id,
        university,
        title,
        subject,
        description,
        category,
        file_name,
        file_path,
        file_type,
        created_at
     FROM study_materials
     WHERE university = ?
     ORDER BY created_at DESC"
);


    $stmt->execute([$user["university"]]);
    $materials = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        "success" => true,
        "message" => "Study materials fetched successfully.",
        "materials" => $materials
    ]);
} catch (Throwable $e) {
    error_log("Fetch materials failed: " . $e->getMessage());

    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Could not fetch study materials."
    ]);
}
?>
