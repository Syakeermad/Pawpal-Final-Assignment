<?php
include_once("dbconnect.php");
$user_id = $_GET['user_id'];

$sql = "SELECT tbl_donations.*, tbl_pets.pet_name 
        FROM tbl_donations 
        JOIN tbl_pets ON tbl_donations.pet_id = tbl_pets.pet_id 
        WHERE tbl_donations.user_id = '$user_id' 
        ORDER BY donation_date DESC";

$result = $conn->query($sql);

$donations = [];
if ($result->num_rows > 0) {
    while($row = $result->fetch_assoc()) {
        $donations[] = $row;
    }
}

echo json_encode(['success' => true, 'data' => $donations]);
?>
