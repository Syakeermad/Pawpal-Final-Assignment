<?php
if (!isset($_POST['email']) || !isset($_POST['password'])) {
    $response = array('success' => false, 'message' => 'Missing email or password');
    echo json_encode($response);
    exit;
}

include_once("dbconnect.php");

$email = $_POST['email'];
$password = sha1($_POST['password']); // Hash input password to compare

$sqllogin = "SELECT * FROM tbl_users WHERE email = '$email' AND password = '$password'";
$result = $conn->query($sqllogin);

if ($result->num_rows > 0) {
    $row = $result->fetch_assoc();
    $user_data = array(
        'user_id' => $row['user_id'],
        'name' => $row['name'],
        'email' => $row['email'],
        'phone' => $row['phone'],
        'reg_date' => $row['reg_date'],
        'profile_image' => $row['photo']
    );
    $response = array('success' => true, 'message' => 'Login successful', 'data' => $user_data);
    echo json_encode($response);
} else {
    $response = array('success' => false, 'message' => 'Invalid email or password');
    echo json_encode($response);
}
?>
