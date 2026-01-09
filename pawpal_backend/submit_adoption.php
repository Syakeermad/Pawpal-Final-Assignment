<?php
include_once("dbconnect.php");
$input = json_decode(file_get_contents('php://input'), true);

if (!$input) {
    echo json_encode(['success' => false, 'message' => 'Invalid input']);
    exit;
}

$user_id = $input['user_id'];
$pet_id = $input['pet_id'];
$motivation = $input['motivation'];

$sql = "INSERT INTO tbl_adoptions (user_id, pet_id, motivation) VALUES ('$user_id', '$pet_id', '$motivation')";

if ($conn->query($sql) === TRUE) {
    echo json_encode(['success' => true, 'message' => 'Adoption request submitted']);
} else {
    echo json_encode(['success' => false, 'message' => 'Error: ' . $conn->error]);
}
?>
