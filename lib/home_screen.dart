import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'user.dart';
import 'submit_pet_screen.dart';
import 'public_pets_screen.dart';
import 'my_donations_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  List<dynamic> _pets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPets();
  }

  // Asynchronously fetches the list of pets submitted by the current user from the API
  Future<void> _fetchPets() async {
    final String url =
        "http://10.0.2.2/pawpal_backend/get_my_pets.php?user_id=${widget.user.userId}";
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          setState(() {
            _pets = data['data'];
            _isLoading = false;
          });
        } else {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // Builds the UI list for the "My Pets" tab
  Widget _buildMyPetsList() {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _pets.isEmpty
            ? const Center(child: Text("No submissions yet."))
            : ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: _pets.length,
                itemBuilder: (context, index) {
                  final pet = _pets[index];
                  String? firstImage;
                  if (pet['image_paths'] != null &&
                      pet['image_paths'].isNotEmpty) {
                    firstImage = pet['image_paths'][0];
                  }
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: firstImage != null
                          ? Image.network(
                              "http://10.0.2.2/pawpal_backend/uploads/$firstImage",
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover)
                          : const Icon(Icons.pets),
                      title: Text(pet['pet_name']),
                      subtitle: Text(pet['category']),
                    ),
                  );
                },
              );
  }

  @override
  Widget build(BuildContext context) {
    // List of widgets corresponding to the bottom navigation tabs
    final List<Widget> _pages = [
      PublicPetsScreen(user: widget.user), // Task 1
      _buildMyPetsList(), // Existing "My Pets"
      MyDonationsScreen(user: widget.user), // Task 3
      ProfileScreen(user: widget.user), // Task 4
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("PawPal Home"),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.public), label: "Public"),
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: "My Pets"),
          BottomNavigationBarItem(
              icon: Icon(Icons.volunteer_activism), label: "Donations"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
      // Only show the "Add Pet" floating button when on the "My Pets" tab (index 1)
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => SubmitPetScreen(user: widget.user)),
                );
                if (result == true) _fetchPets();
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
