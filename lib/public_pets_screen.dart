import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'user.dart';
import 'pet_details_screen.dart';

class PublicPetsScreen extends StatefulWidget {
  final User user;
  const PublicPetsScreen({super.key, required this.user});

  @override
  State<PublicPetsScreen> createState() => _PublicPetsScreenState();
}

class _PublicPetsScreenState extends State<PublicPetsScreen> {
  List<dynamic> _pets = [];
  bool _isLoading = true;
  String _search = "";
  String _filterType = "All";
  final List<String> _types = ["All", "Cat", "Dog", "Rabbit", "Other"];

  @override
  void initState() {
    super.initState();
    _fetchPets();
  }

  // Fetches all pets from the backend, applying search query and type filters
  Future<void> _fetchPets() async {
    setState(() => _isLoading = true);
    String url =
        "http://10.0.2.2/pawpal_backend/get_all_pets.php?search=$_search&type=$_filterType";
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          setState(() => _pets = data['data']);
        }
      }
    } catch (e) {
      print(e);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                // Search bar triggers a re-fetch on every text change
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: "Search pet name...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    _search = val;
                    _fetchPets();
                  },
                ),
              ),
              const SizedBox(width: 10),
              // Dropdown for filtering pets by category (e.g., Cat, Dog)
              DropdownButton<String>(
                value: _filterType,
                items: _types
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (val) {
                  setState(() => _filterType = val!);
                  _fetchPets();
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _pets.isEmpty
                  ? const Center(child: Text("No pets found"))
                  : ListView.builder(
                      itemCount: _pets.length,
                      itemBuilder: (context, index) {
                        final pet = _pets[index];
                        String? image = (pet['image_paths'] != null &&
                                pet['image_paths'].isNotEmpty)
                            ? pet['image_paths'][0]
                            : null;
                        return Card(
                          margin: const EdgeInsets.all(8),
                          child: ListTile(
                            leading: image != null
                                ? Image.network(
                                    "http://10.0.2.2/pawpal_backend/uploads/$image",
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover)
                                : const Icon(Icons.pets),
                            title: Text(pet['pet_name']),
                            subtitle:
                                Text("${pet['pet_type']} • ${pet['category']}"),
                            trailing:
                                const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => PetDetailsScreen(
                                        user: widget.user, pet: pet)),
                              );
                            },
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
