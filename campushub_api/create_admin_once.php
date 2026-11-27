
<?php
session_start();

// Allow this setup page only from the same computer.
$allowedAddresses = ["127.0.0.1", "::1"];

if (!in_array($_SERVER["REMOTE_ADDR"] ?? "", $allowedAddresses, true)) {
    http_response_code(403);
    exit("Access denied.");
}

$host = "localhost";
$dbname = "campus_hub";
$dbUser = "root";
$dbPassword = "";

$message = "";

try {
    $pdo = new PDO(
        "mysql:host=$host;dbname=$dbname;charset=utf8mb4",
        $dbUser,
        $dbPassword,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]
    );
} catch (PDOException $e) {
    http_response_code(500);
    exit("Database connection failed. Check your XAMPP MySQL settings.");
}

// Do not allow this setup page to create a duplicate account.
$check = $pdo->prepare(
    "SELECT id FROM users WHERE user_id = ? OR email = ? LIMIT 1"
);
$check->execute(["ADMIN001", "admin@ex.com"]);
$alreadyExists = (bool) $check->fetch();

if ($_SERVER["REQUEST_METHOD"] === "POST" && !$alreadyExists) {
    if (
        !isset($_POST["csrf_token"], $_SESSION["csrf_token"]) ||
        !hash_equals($_SESSION["csrf_token"], $_POST["csrf_token"])
    ) {
        http_response_code(403);
        exit("Invalid request. Refresh the page and try again.");
    }

    $password = $_POST["password"] ?? "";
    $confirmPassword = $_POST["confirm_password"] ?? "";

    if (strlen($password) < 12) {
        $message = "Use a password with at least 12 characters.";
    } elseif ($password !== $confirmPassword) {
        $message = "The passwords do not match.";
    } else {
        try {
            $passwordHash = password_hash(
                $password,
                PASSWORD_DEFAULT
            );

            $insert = $pdo->prepare(
                "INSERT INTO users
                    (full_name, user_id, email, password_hash,
                     role, university, course, semester)
                 VALUES (?, ?, ?, ?, ?, ?, NULL, NULL)"
            );

            $insert->execute([
                "CampusHub Administrator",
                "ADMIN001",
                "admin@ex.com",
                $passwordHash,
                "admin",
                "LJ University",
            ]);

            $message = "Admin account created successfully. Delete this setup file now.";
            $alreadyExists = true;
            unset($_SESSION["csrf_token"]);
        } catch (PDOException $e) {
            $message = "Account creation failed. Check whether the ID or email already exists.";
        }
    }
}

if (!isset($_SESSION["csrf_token"]) && !$alreadyExists) {
    $_SESSION["csrf_token"] = bin2hex(random_bytes(32));
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>CampusHub Admin Setup</title>
</head>
<body>
    <h2>CampusHub — Initial Admin Setup</h2>

    <?php if ($message !== ""): ?>
        <p><?= htmlspecialchars($message, ENT_QUOTES, "UTF-8") ?></p>
    <?php endif; ?>

    <?php if ($alreadyExists): ?>
        <p>An account with ADMIN001 or admin@ex.com already exists.
           No new account was created.</p>
    <?php else: ?>
        <p>Create a strong password with at least 12 characters.
           Do not share it with anyone.</p>

        <form method="post">
            <input
                type="hidden"
                name="csrf_token"
                value="<?= htmlspecialchars($_SESSION["csrf_token"], ENT_QUOTES, "UTF-8") ?>"
            >

            <label>
                Admin password:
                <input type="password" name="password"
                       minlength="12" required autocomplete="new-password">
            </label>
            <br><br>

            <label>
                Confirm password:
                <input type="password" name="confirm_password"
                       minlength="12" required autocomplete="new-password">
            </label>
            <br><br>

            <button type="submit">Create Admin Account</button>
        </form>
    <?php endif; ?>
</body>
</html>