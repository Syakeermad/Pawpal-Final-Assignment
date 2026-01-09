<?php
include_once("dbconnect.php");

if (!isset($_GET['user_id'])) {
    echo json_encode(['success' => false, 'message' => 'Missing user_id']);
    exit;
}

$user_id = $_GET['user_id'];

$sql = "SELECT * FROM tbl_pets WHERE user_id = '$user_id' ORDER BY created_at DESC";
$result = $conn->query($sql);

$pets = [];
if ($result->num_rows > 0) {
    while($row = $result->fetch_assoc()) {
        // Decode JSON string of images back to array
        $row['image_paths'] = json_decode($row['image_paths']);
        $pets[] = $row;
    }
}

echo json_encode(['success' => true, 'data' => $pets]);
?>
