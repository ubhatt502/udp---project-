
<?php
require_once "db.php";

header("Content-Type: text/plain; charset=UTF-8");

$name = "Professor";
$userId = "professor@ex.com";
$email = "professor@ex.com";
$password = "professor@12345";
$role = "professor";
$university = "LJ University";

$check = $pdo->prepare(
    "SELECT id FROM users WHERE user_id = ? OR email = ?"
);
$check->execute([$userId, $email]);

if ($check->fetch()) {
    echo "Account already exists. No changes made.";
    exit;
}

$stmt = $pdo->prepare(
    "INSERT INTO users
    (full_name, user_id, email, password_hash, role, university, course, semester)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)"
);

$stmt->execute([
    $name,
    $userId,
    $email,
    password_hash($password, PASSWORD_DEFAULT),
    $role,
    $university,
    "BCA",
    "Semester 5"
]);

echo "Professor account created successfully!";
?>