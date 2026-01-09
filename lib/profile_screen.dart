import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'user.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final User user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  File? _image;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.user.name ?? "";
    _phoneController.text = widget.user.phone ?? "";
  }

  // Pick a new profile image from gallery
  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _image = File(picked.path));
    }
  }

  // Send updated profile data (including Base64 image) to the server
  Future<void> _updateProfile() async {
    String? base64Image;
    if (_image != null) {
      base64Image = base64Encode(await _image!.readAsBytes());
    }

    Map<String, String> body = {
      "user_id": widget.user.userId ?? "",
      "name": _nameController.text,
      "phone": _phoneController.text,
    };
    if (base64Image != null) {
      body["image"] = base64Image;
    }

    try {
      final response = await http.post(
        Uri.parse("http://10.0.2.2/pawpal_backend/update_profile.php"),
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          // Update local user object state to reflect changes immediately
          setState(() {
            widget.user.name = data['data']['name'];
            widget.user.phone = data['data']['phone'];
            widget.user.profileImage = data['data']['profile_image'];
            _isEditing = false;
          });

          final prefs = await SharedPreferences.getInstance();
          // Note: In a real app, you'd update all fields in prefs
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text("Profile Updated")));
        }
      }
    } catch (e) {
      print("Error updating profile: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Update failed")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          GestureDetector(
            onTap: _isEditing ? _pickImage : null,
            child: CircleAvatar(
              radius: 50,
              backgroundImage: _image != null
                  ? FileImage(_image!)
                  : (widget.user.profileImage != null
                      ? NetworkImage(
                              "http://10.0.2.2/pawpal_backend/uploads/${widget.user.profileImage}")
                          as ImageProvider
                      : null),
              child: widget.user.profileImage == null && _image == null
                  ? const Icon(Icons.person, size: 50)
                  : null,
            ),
          ),
          if (_isEditing)
            const Text("Tap to change photo", style: TextStyle(fontSize: 12)),
          const SizedBox(height: 20),
          TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Name"),
              enabled: _isEditing),
          TextField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: "Phone"),
              enabled: _isEditing),
          const SizedBox(height: 20),
          if (_isEditing)
            ElevatedButton(
                onPressed: _updateProfile, child: const Text("Save Changes"))
          else
            ElevatedButton(
                onPressed: () => setState(() => _isEditing = true),
                child: const Text("Edit Profile")),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () async {
              // Clear session data and logout
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()));
            },
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
          )
        ],
      ),
    );
  }
}
