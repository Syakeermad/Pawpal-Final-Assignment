PawPal – Pet Adoption & Donation App

PawPal is a Flutter + PHP + MySQL application that allows users to browse pets, make adoption requests, donate to pets in need, and manage their profile.

Features
-User login and registration
-Public pet listing with search and filter
-Pet details screen
-Submit adoption request
-Donate (money, food, medical)
-View donation history
-Submit pet (with images + location)
-View and update profile
-Logout (SharedPreferences)

Project Setup

Backend (PHP + MySQL)
1. Copy backend folder into:
2. htdocs/pawpal_backend/
3. Start Apache + MySQL in XAMPP
4. Create database: pawpal_db
5. Import SQL or create tables manually
6. Check database config in dbconnect.php

Flutter App

1. Open project folder in VS Code / Android Studio
2. Run:
flutter pub get
3. Make sure API base URL points to:
http://10.0.2.2/pawpal_backend/
4. Launch the app:
flutter run

API Usage
The app communicates with PHP backend using HTTP POST/GET and returns JSON.

Main endpoints used:
-login_user.php
-register_user.php
-get_all_pets.php
-get_my_pets.php
-submit_pet.php
-submit_adoption.php
-submit_donation.php
-get_my_donations.php
-update_profile.php

Status
The app is running and ready for demonstration.