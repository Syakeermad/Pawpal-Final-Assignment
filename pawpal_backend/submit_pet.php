<?php
include_once("dbconnect.php");

// Ensure uploads directory exists
if (!is_dir('uploads')) {
    mkdir('uploads', 0777, true);
}

// Get JSON input
$input = json_decode(file_get_contents('php://input'), true);

if (!$input) {
    echo json_encode(['success' => false, 'message' => 'Invalid input']);
    exit;
}

$user_id = $input['user_id'];
$pet_name = $input['pet_name'];
$pet_type = $input['pet_type'];
$category = $input['category'];
$description = $input['description'];
$lat = $input['lat'];
$lng = $input['lng'];
$images = $input['images']; // Array of base64 strings

$saved_image_paths = [];

foreach ($images as $index => $base64_string) {
    // Generate unique filename
    $filename = "pet_" . $user_id . "_" . time() . "_" . $index . ".jpg";
    $path = "uploads/" . $filename;
    
    // Decode base64 (remove header if present)
    if (strpos($base64_string, ',') !== false) {
        $base64_string = explode(',', $base64_string)[1];
    }
    $decoded_image = base64_decode($base64_string);
    
    // Save file using file_put_contents as required
    if (file_put_contents($path, $decoded_image)) {
        $saved_image_paths[] = $filename;
    }
}

// Store paths as JSON string in DB
$image_paths_json = json_encode($saved_image_paths);

$sql = "INSERT INTO tbl_pets (user_id, pet_name, pet_type, category, description, image_paths, lat, lng) 
        VALUES ('$user_id', '$pet_name', '$pet_type', '$category', '$description', '$image_paths_json', '$lat', '$lng')";

if ($conn->query($sql) === TRUE) {
    echo json_encode(['success' => true, 'message' => 'Pet submitted successfully']);
} else {
    echo json_encode(['success' => false, 'message' => 'Database Error: ' . $conn->error]);
}
?>
