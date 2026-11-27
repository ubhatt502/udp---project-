
<?php

require_once "auth.php";

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(204);
    exit;
}

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Use POST to upload study materials."
    ]);
    exit;
}

try {
    $user = authenticateUser($pdo);

    // Only professors can upload materials.
    if (($user["role"] ?? "") !== "professor") {
        http_response_code(403);
        echo json_encode([
            "success" => false,
            "message" => "Only professors can upload study materials."
        ]);
        exit;
    }

    // Read form fields.
    $title = trim($_POST["title"] ?? "");
    $subject = trim($_POST["subject"] ?? "");
    $description = trim($_POST["description"] ?? "");
    $category = trim($_POST["category"] ?? "");

    // Allowed categories.
    $allowedCategories = [
        "Notes",
        "Previous Papers",
        "Syllabus",
        "PPTs",
        "Timetables",
        "Videos",
        "Other"
    ];

    if ($title === "" || $subject === "") {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Title and subject are required."
        ]);
        exit;
    }

    if (!in_array($category, $allowedCategories, true)) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Please select a valid material category."
        ]);
        exit;
    }

    // Validate uploaded file.
    if (!isset($_FILES["file"])) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Please select a file."
        ]);
        exit;
    }

    $file = $_FILES["file"];

    if ($file["error"] !== UPLOAD_ERR_OK) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "File upload failed. Error code: "
                . $file["error"]
        ]);
        exit;
    }

    // Supported academic document formats.
    $allowedTypes = [
        "pdf" => ["application/pdf"],
        "doc" => ["application/msword"],
        "docx" => [
            "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
        ],
        "ppt" => ["application/vnd.ms-powerpoint"],
        "pptx" => [
            "application/vnd.openxmlformats-officedocument.presentationml.presentation"
        ],
        "txt" => ["text/plain"]
    ];

    $extension = strtolower(
        pathinfo($file["name"], PATHINFO_EXTENSION)
    );

    if (!isset($allowedTypes[$extension])) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" =>
                "Allowed formats: PDF, DOC, DOCX, PPT, PPTX and TXT."
        ]);
        exit;
    }

    if ($file["size"] > 10 * 1024 * 1024) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Maximum file size is 10 MB."
        ]);
        exit;
    }

    // Verify actual MIME type.
    $finfo = new finfo(FILEINFO_MIME_TYPE);
    $mimeType = $finfo->file($file["tmp_name"]);

    if (!in_array($mimeType, $allowedTypes[$extension], true)) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" =>
                "The file content does not match its extension."
        ]);
        exit;
    }

    // Create the materials upload directory if necessary.
    $uploadDirectory = __DIR__ . "/uploads/materials/";

    if (!is_dir($uploadDirectory)) {
        if (
            !mkdir($uploadDirectory, 0755, true) &&
            !is_dir($uploadDirectory)
        ) {
            http_response_code(500);
            echo json_encode([
                "success" => false,
                "message" => "Could not create the upload folder."
            ]);
            exit;
        }
    }

    // Generate a unique server-side filename.
    $storedFileName = bin2hex(random_bytes(16)) . "." . $extension;
    $absolutePath = $uploadDirectory . $storedFileName;
    $relativePath = "uploads/materials/" . $storedFileName;

    if (!move_uploaded_file($file["tmp_name"], $absolutePath)) {
        http_response_code(500);
        echo json_encode([
            "success" => false,
            "message" => "Could not save the uploaded file."
        ]);
        exit;
    }

    try {
        // Save material details, including the selected category.
        $stmt = $pdo->prepare(
            "INSERT INTO study_materials
            (
                professor_id,
                university,
                title,
                subject,
                description,
                category,
                file_name,
                file_path,
                file_type
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)"
        );

        $stmt->execute([
            $user["id"],
            $user["university"],
            $title,
            $subject,
            $description,
            $category,
            basename($file["name"]),
            $relativePath,
            $extension
        ]);

        echo json_encode([
            "success" => true,
            "message" => "Study material uploaded successfully.",
            "material" => [
                "id" => $pdo->lastInsertId(),
                "title" => $title,
                "subject" => $subject,
                "description" => $description,
                "category" => $category,
                "file_name" => basename($file["name"]),
                "file_type" => $extension,
                "university" => $user["university"]
            ]
        ]);

    } catch (Throwable $e) {
        if (file_exists($absolutePath)) {
            unlink($absolutePath);
        }

        throw $e;
    }

} catch (Throwable $e) {
    error_log("Study material upload failed: " . $e->getMessage());

    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Could not save the study material details."
    ]);
}
?>