<?php
error_reporting(0); // Suppress warnings to ensure clean JSON output
header("Content-Type: application/json");
include_once("dbconnect.php");

if (!isset($_POST['user_id']) || !isset($_POST['name']) || !isset($_POST['phone'])) {
    echo json_encode(array('success' => false, 'message' => 'Missing required fields'));
    exit;
}

$user_id = $_POST['user_id'];
$name = $_POST['name'];
$phone = $_POST['phone'];
$image = isset($_POST['image']) ? $_POST['image'] : null;

$sql = "UPDATE tbl_users SET name = '$name', phone = '$phone'";

if ($image) {
    // Ensure uploads directory exists
    if (!is_dir('uploads')) {
        mkdir('uploads', 0777, true);
    }

    $image_name = "profile_" . $user_id . "_" . time() . ".jpg";
    $path = "uploads/" . $image_name;
    
    if (file_put_contents($path, base64_decode($image))) {
        $sql .= ", photo = '$image_name'";
    }
}

$sql .= " WHERE user_id = '$user_id'";

if ($conn->query($sql) === TRUE) {
    // Fetch updated user data to return
    $result = $conn->query("SELECT * FROM tbl_users WHERE user_id = '$user_id'");
    $row = $result->fetch_assoc();
    
    // Map 'photo' column to 'profile_image' for the app
    $row['profile_image'] = $row['photo'];
    
    $response = array(
        'success' => true, 
        'message' => 'Profile updated',
        'data' => $row
    );
    echo json_encode($response);
} else {
    echo json_encode(array('success' => false, 'message' => 'Update failed'));
}
?>