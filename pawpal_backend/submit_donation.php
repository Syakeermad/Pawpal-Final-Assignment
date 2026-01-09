<?php
include_once("dbconnect.php");
$input = json_decode(file_get_contents('php://input'), true);

if (!$input) {
    echo json_encode(['success' => false, 'message' => 'Invalid input']);
    exit;
}

$user_id = $input['user_id'];
$pet_id = $input['pet_id'];
$donation_type = $input['donation_type'];
$amount = isset($input['amount']) ? $input['amount'] : 0;
$description = isset($input['description']) ? $input['description'] : "";

$sql = "INSERT INTO tbl_donations (user_id, pet_id, donation_type, amount, description) 
        VALUES ('$user_id', '$pet_id', '$donation_type', '$amount', '$description')";

if ($conn->query($sql) === TRUE) {
    echo json_encode(['success' => true, 'message' => 'Donation successful']);
} else {
    echo json_encode(['success' => false, 'message' => 'Error: ' . $conn->error]);
}
?>
