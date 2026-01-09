<?php
include_once("dbconnect.php");

// Ensure uploads directory exists
if (!is_dir('uploads')) {
    mkdir('uploads', 0777, true);
}

$input = json_decode(file_get_contents('php://input'), true);
$user_id = $input['user_id'];
$name = $input['name'];
$phone = $input['phone'];
$image = isset($input['image']) ? $input['image'] : null;

$sql = "UPDATE tbl_users SET name='$name', phone='$phone'";

if ($image) {
    $filename = "profile_" . $user_id . "_" . time() . ".jpg";
    $path = "uploads/" . $filename;
    if (strpos($image, ',') !== false) {
        $image = explode(',', $image)[1];
    }
    file_put_contents($path, base64_decode($image));
    $sql .= ", profile_image='$filename'";
}

$sql .= " WHERE user_id='$user_id'";

if ($conn->query($sql) === TRUE) {
    // Fetch updated user data to return
    $result = $conn->query("SELECT * FROM tbl_users WHERE user_id='$user_id'");
    $row = $result->fetch_assoc();
    echo json_encode(['success' => true, 'message' => 'Profile updated', 'data' => $row]);
} else {
    echo json_encode(['success' => false, 'message' => 'Error: ' . $conn->error]);
}
?>
