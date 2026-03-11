import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'your_booking_screen.dart';

class StudentSessionsScreen extends StatefulWidget {
  final UserModel user;
  const StudentSessionsScreen({super.key, required this.user});

  @override
  State<StudentSessionsScreen> createState() => _StudentSessionsScreenState();
}

class _StudentSessionsScreenState extends State<StudentSessionsScreen> {
  List counsellors = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCounsellors();
  }

  Future<void> fetchCounsellors() async {
    try {
      final response = await http.get(
        Uri.parse('http://192.168.100.5:8000/counsellors'),
      );
      if (response.statusCode == 200) {
        setState(() {
          counsellors = jsonDecode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Counsellors"),
        centerTitle: true,
      ),
      // --- UPDATED: FLOATING ACTION BUTTON AT BOTTOM CENTER ---
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => YourBookingScreen()),
          );
        },
        backgroundColor: AppTheme.primaryBlue,
        icon: const Icon(Icons.history_rounded, color: Colors.white),
        label: const Text(
          "Your Bookings",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: fetchCounsellors,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80), // Padding to avoid overlap
          itemCount: counsellors.length,
          itemBuilder: (context, index) {
            final c = counsellors[index];
            return _CounsellorListCard(
              name: c['full_name'],
              specialization: c['specialization'] ?? "Mental Health Expert",
              college: c['college_name'] ?? "Haven Partner",
              onTap: () => _showRequestDialog(c['id'].toString()),
            );
          },
        ),
      ),
    );
  }

  void _showRequestDialog(String counsellorId) {
    final noteController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Request Session"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("How can this counsellor help you today?"),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "E.g., I'm feeling overwhelmed with exams...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: AppTheme.lightGray.withOpacity(0.3),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              const storage = FlutterSecureStorage();
              String? token = await storage.read(key: 'jwt_token');

              final response = await http.post(
                Uri.parse('http://192.168.100.5:8000/sessions/request'),
                headers: {
                  'Content-Type': 'application/json',
                  'Authorization': 'Bearer $token',
                },
                body: jsonEncode({
                  'counsellor_id': counsellorId,
                  'request_note': noteController.text,
                }),
              );

              if (response.statusCode == 200 && mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Request sent successfully!"),
                    backgroundColor: AppTheme.accentGreen,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text("Send Request"),
          ),
        ],
      ),
    );
  }
}

class _CounsellorListCard extends StatelessWidget {
  final String name;
  final String specialization;
  final String college;
  final VoidCallback onTap;

  const _CounsellorListCard({
    required this.name,
    required this.specialization,
    required this.college,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppTheme.lightGray),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
              child: const Icon(Icons.person, color: AppTheme.primaryBlue, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(specialization, style: TextStyle(color: AppTheme.mediumText, fontSize: 14)),
                  Text(college, style: TextStyle(color: AppTheme.primaryBlue.withOpacity(0.7), fontSize: 12)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text("Request"),
            ),
          ],
        ),
      ),
    );
  }
}