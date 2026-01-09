import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'user.dart';

class PetDetailsScreen extends StatefulWidget {
  final User user;
  final Map<String, dynamic> pet;
  const PetDetailsScreen({super.key, required this.user, required this.pet});

  @override
  State<PetDetailsScreen> createState() => _PetDetailsScreenState();
}

class _PetDetailsScreenState extends State<PetDetailsScreen> {
  final TextEditingController _motivationController = TextEditingController();
  final TextEditingController _donationAmountController =
      TextEditingController();
  final TextEditingController _donationDescController = TextEditingController();
  String _donationType = "Money";

  // Sends an adoption request to the backend
  Future<void> _adoptPet() async {
    if (_motivationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enter motivation")));
      return;
    }
    final response = await http.post(
      Uri.parse("http://10.0.2.2/pawpal_backend/submit_adoption.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "user_id": widget.user.userId,
        "pet_id": widget.pet['pet_id'],
        "motivation": _motivationController.text
      }),
    );
    // Handle response...
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Adoption Request Sent!")));
  }

  // Processes a donation for the pet
  Future<void> _donate() async {
    final response = await http.post(
      Uri.parse("http://10.0.2.2/pawpal_backend/submit_donation.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "user_id": widget.user.userId,
        "pet_id": widget.pet['pet_id'],
        "donation_type": _donationType,
        "amount": _donationAmountController.text,
        "description": _donationDescController.text
      }),
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Donation Successful!")));
  }

  // Displays a dialog to capture adoption motivation
  void _showAdoptDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Adopt Pet"),
        content: TextField(
          controller: _motivationController,
          decoration:
              const InputDecoration(labelText: "Why do you want to adopt?"),
          maxLines: 3,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
              onPressed: _adoptPet, child: const Text("Submit Request")),
        ],
      ),
    );
  }

  // Displays a dialog to select donation type and amount/description
  void _showDonateDialog() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Donate"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButton<String>(
                  value: _donationType,
                  items: ["Money", "Food", "Medical"]
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (val) => setState(() => _donationType = val!),
                ),
                if (_donationType == "Money")
                  TextField(
                      controller: _donationAmountController,
                      decoration:
                          const InputDecoration(labelText: "Amount (RM)"),
                      keyboardType: TextInputType.number),
                if (_donationType != "Money")
                  TextField(
                      controller: _donationDescController,
                      decoration: const InputDecoration(
                          labelText: "Description (e.g., 2 bags of food)")),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Cancel")),
              ElevatedButton(onPressed: _donate, child: const Text("Donate")),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> images = widget.pet['image_paths'] ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(widget.pet['pet_name'])),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (images.isNotEmpty)
              SizedBox(
                // PageView allows swiping through multiple pet images
                height: 250,
                child: PageView.builder(
                  itemCount: images.length,
                  itemBuilder: (ctx, i) => Image.network(
                      "http://10.0.2.2/pawpal_backend/uploads/${images[i]}",
                      fit: BoxFit.cover),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.pet['pet_name'],
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.bold)),
                  Text(
                      "Type: ${widget.pet['pet_type']} | Category: ${widget.pet['category']}",
                      style: const TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 10),
                  const Text("Description:",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(widget.pet['description']),
                  const SizedBox(height: 10),
                  Text("Posted by: ${widget.pet['owner_name']}",
                      style: const TextStyle(fontStyle: FontStyle.italic)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                          child: ElevatedButton(
                              onPressed: _showAdoptDialog,
                              child: const Text("Request to Adopt"))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange),
                              onPressed: _showDonateDialog,
                              child: const Text("Donate"))),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
