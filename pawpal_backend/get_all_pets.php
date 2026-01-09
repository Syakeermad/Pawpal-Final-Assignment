<?php
include_once("dbconnect.php");

$search = isset($_GET['search']) ? $_GET['search'] : "";
$type = isset($_GET['type']) ? $_GET['type'] : "All";

$sql = "SELECT tbl_pets.*, tbl_users.name as owner_name 
        FROM tbl_pets 
        JOIN tbl_users ON tbl_pets.user_id = tbl_users.user_id 
        WHERE 1=1";

if (!empty($search)) {
    $sql .= " AND pet_name LIKE '%$search%'";
}

if ($type != "All") {
    $sql .= " AND pet_type = '$type'";
}

$sql .= " ORDER BY created_at DESC";

$result = $conn->query($sql);

$pets = [];
if ($result->num_rows > 0) {
    while($row = $result->fetch_assoc()) {
        $row['image_paths'] = json_decode($row['image_paths']);
        $pets[] = $row;
    }
}

echo json_encode(['success' => true, 'data' => $pets]);
?>
