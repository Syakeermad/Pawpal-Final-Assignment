<?php
header("Content-Type: application/json");
include_once "dbconnect.php";

$name = $_POST['name'] ?? '';
$email = $_POST['email'] ?? '';
$phone = $_POST['phone'] ?? '';
$password = $_POST['password'] ?? '';

if (empty($name) || empty($email) || empty($phone) || empty($password)) {
    echo json_encode(["success" => false, "message" => "Missing fields"]);
    exit;
}

// Check existing email
$sql = "SELECT * FROM tbl_users WHERE email = '$email'";
$result = $conn->query($sql);
if ($result->num_rows > 0) {
    echo json_encode(["success" => false, "message" => "Email already registered"]);
    exit;
}

// Hash the password to match login_user.php
$password = sha1($password);

$sql = "INSERT INTO tbl_users(name, email, phone, password) 
        VALUES ('$name', '$email', '$phone', '$password')";

if ($conn->query($sql) === TRUE) {
    echo json_encode(["success" => true, "message" => "Registration successful"]);
} else {
    echo json_encode(["success" => false, "message" => "Database Error"]);
}

$conn->close();
?>
