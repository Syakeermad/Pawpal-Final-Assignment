import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'user.dart';

class MyDonationsScreen extends StatefulWidget {
  final User user;
  const MyDonationsScreen({super.key, required this.user});

  @override
  State<MyDonationsScreen> createState() => _MyDonationsScreenState();
}

class _MyDonationsScreenState extends State<MyDonationsScreen> {
  List<dynamic> _donations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDonations();
  }

  // Fetches the user's donation history from the backend
  Future<void> _fetchDonations() async {
    final response = await http.get(Uri.parse(
        "http://10.0.2.2/pawpal_backend/get_my_donations.php?user_id=${widget.user.userId}"));
    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        if (data['success']) {
          setState(() => _donations = data['data']);
        }
      } catch (e) {
        print("Error decoding JSON: $e");
        print("Server Response: ${response.body}");
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _donations.isEmpty
            ? const Center(child: Text("No donations yet."))
            : ListView.builder(
                itemCount: _donations.length,
                itemBuilder: (context, index) {
                  final d = _donations[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.volunteer_activism,
                          color: Colors.pink),
                      title: Text("Donated to ${d['pet_name']}"),
                      subtitle: Text(d['donation_type'] == "Money"
                          ? "RM ${d['amount']}"
                          : d['description']),
                      trailing:
                          Text(d['donation_date'].toString().split(' ')[0]),
                    ),
                  );
                },
              );
  }
}
