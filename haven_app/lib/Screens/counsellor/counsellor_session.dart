import 'package:flutter/material.dart';
import 'package:haven_app/models/user_model.dart';
// import 'package:cloud_firestore/cloud_firestore.dart'; // If using Firebase
// import 'package:http/http.dart' as http; // If using PostgreSQL API

class SessionsScreen extends StatefulWidget {
  final UserModel user;
  const SessionsScreen({super.key, required this.user});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  // Mock Data - In a real app, this would be a FutureBuilder or StreamBuilder
  final List<Map<String, dynamic>> sessions = [
    {
      "studentName": "Alex Otieno",
      "studentId": "STU101",
      "time": "10:30 AM",
      "date": "Today",
      "type": "Video Call",
      "concern": "Academic Stress",
      "urgency": "High",
      "image": "https://ui-avatars.com/api/?name=Alex+Otieno&background=random",
    },
    {
      "studentName": "Mercy Chep",
      "studentId": "STU204",
      "time": "02:15 PM",
      "date": "Today",
      "type": "Chat Only",
      "concern": "Social Anxiety",
      "urgency": "Medium",
      "image": "https://ui-avatars.com/api/?name=Mercy+Chep&background=random",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSessionHeader(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final session = sessions[index];
              return _sessionCard(session);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSessionHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Active Sessions",
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                "Manage your daily appointments",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.filter_list, color: Colors.white),
          )
        ],
      ),
    );
  }

  Widget _sessionCard(Map<String, dynamic> session) {
    Color urgencyColor = session['urgency'] == "High" ? Colors.redAccent : Colors.orangeAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(15),
            leading: CircleAvatar(
              radius: 25,
              backgroundImage: NetworkImage(session['image']),
            ),
            title: Text(
              session['studentName'],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF002366)),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text("Concern: ${session['concern']}"),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text("${session['time']} | ${session['type']}", style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: urgencyColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                session['urgency'],
                style: TextStyle(color: urgencyColor, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _viewStudentProfile(session),
                    icon: const Icon(Icons.person_search, size: 18),
                    label: const Text("View History"),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Backend Logic: Update session status to 'In Progress'
                    },
                    icon: const Icon(Icons.videocam, size: 18),
                    label: const Text("Start Session"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0047AB),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  void _viewStudentProfile(Map<String, dynamic> session) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(25),
          height: 350,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(radius: 30, backgroundImage: NetworkImage(session['image'])),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(session['studentName'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text("ID: ${session['studentId']}", style: const TextStyle(color: Colors.grey)),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 20),
              const Text("Clinical Notes / Context", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text(
                "Student has reported increased anxiety regarding final year projects. Previously had 2 sessions in Jan 2026. Prefers evening calls.",
                style: TextStyle(color: Colors.black87),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close Preview"),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}