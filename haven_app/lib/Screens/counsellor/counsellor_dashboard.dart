import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:haven_app/models/user_model.dart';
import 'counsellor_session.dart';
import 'counsellor_community.dart';
import 'counsellor_profile.dart';

class CounsellorDashboard extends StatefulWidget {
  final UserModel user;

  const CounsellorDashboard({super.key, required this.user});

  @override
  State<CounsellorDashboard> createState() => _CounsellorDashboardState();
}

class _CounsellorDashboardState extends State<CounsellorDashboard> {
  int navIndex = 0;
  final storage = const FlutterSecureStorage();
  final TextEditingController _quoteController = TextEditingController();

  // --- API LOGIC ---

  Future<void> _postQuote() async {
    if (_quoteController.text.trim().isEmpty) return;

    try {
      String? token = await storage.read(key: 'jwt_token');
      final response = await http.post(
        Uri.parse('http://192.168.100.5:8000/quotes/post'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'content': _quoteController.text.trim()}),
      );

      if (response.statusCode == 200 && mounted) {
        _quoteController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Motivation posted to students!")),
        );
      }
    } catch (e) {
      debugPrint("Quote Error: $e");
    }
  }

  Future<List<dynamic>> fetchIncomingRequests() async {
    try {
      String? token = await storage.read(key: 'jwt_token');
      final response = await http.get(
        Uri.parse('http://192.168.100.5:8000/sessions/incoming'),
        headers: {'Authorization': 'Bearer $token'},
      );
      return response.statusCode == 200 ? jsonDecode(response.body) : [];
    } catch (e) {
      return [];
    }
  }

  Future<void> updateRequestStatus(String sessionId, String status) async {
    try {
      String? token = await storage.read(key: 'jwt_token');
      final response = await http.patch(
        Uri.parse('http://192.168.100.5:8000/sessions/update-status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'session_id': sessionId, 'status': status}),
      );
      if (response.statusCode == 200) setState(() {});
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // --- UI VIEWS ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildProfessionalDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF001540),
        elevation: 0,
        centerTitle: true,
        title: const Text("HAVEN PRO",
            style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w900, color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF001540), Color(0xFF0047AB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _getBodyView(),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _getBodyView() {
    switch (navIndex) {
      case 0: return _buildMainDashboard();
      case 1: return SessionsScreen(user: widget.user);
      case 2: return CommunityScreen(user: widget.user);
      case 3: return CounselorProfileScreen(user: widget.user);
      default: return _buildMainDashboard();
    }
  }

  Widget _buildMainDashboard() {
    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _profileHeader(),
            const SizedBox(height: 25),
            _motivationPostingCard(),
            const SizedBox(height: 25),
            _trendChart(),
            const SizedBox(height: 25),
            _appointmentsSection(),
            const SizedBox(height: 100), // Extra space for scrolling
          ],
        ),
      ),
    );
  }

  // --- REFINED UI COMPONENTS ---

  Widget _profileHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFF0047AB),
              child: Text(widget.user.fullName[0],
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Welcome,", style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
              Text("Dr. ${widget.user.fullName}",
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _motivationPostingCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Colors.amber, size: 20),
              SizedBox(width: 8),
              Text("Daily Motivation", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _quoteController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: "Share an encouraging message with students...",
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: _postQuote,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text("Post Update"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0047AB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _trendChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Caseload Distribution", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: PieChart(
              PieChartData(
                sectionsSpace: 5,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(value: 40, title: 'Anxiety', color: Colors.blueAccent, radius: 40, titleStyle: const TextStyle(fontSize: 10, color: Colors.white)),
                  PieChartSectionData(value: 35, title: 'Stress', color: Colors.redAccent, radius: 40, titleStyle: const TextStyle(fontSize: 10, color: Colors.white)),
                  PieChartSectionData(value: 25, title: 'Exam', color: Colors.amber, radius: 40, titleStyle: const TextStyle(fontSize: 10, color: Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _appointmentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Pending Requests", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 15),
        FutureBuilder<List<dynamic>>(
          future: fetchIncomingRequests(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Colors.white));
            if (!snapshot.hasData || snapshot.data!.isEmpty) return const Text("No new requests.", style: TextStyle(color: Colors.white70));

            return SizedBox(
              height: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final req = snapshot.data![index];
                  return _requestCard(req['session_id'], req['student_name'], req['note'] ?? "No note", req['created_at']);
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _requestCard(String id, String name, String note, String date) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text(note, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => updateRequestStatus(id, 'approved'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  child: const Text("Accept"),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => updateRequestStatus(id, 'cancelled'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text("Reject"),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // --- PROFESSIONAL DRAWER ---

  Widget _buildProfessionalDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF001540),
      child: Column(
        children: [
          _drawerHeader(),
          const SizedBox(height: 10),
          _drawerTile(Icons.analytics_outlined, "Insights & Analytics", 0),
          _drawerTile(Icons.calendar_month_outlined, "Master Schedule", 1),
          _drawerTile(Icons.people_outline, "Community Portal", 2),
          _drawerTile(Icons.shield_outlined, "Privacy & Data", 0),
          const Spacer(),
          const Divider(color: Colors.white10),
          _drawerTile(Icons.logout_rounded, "Sign Out", -1, isExit: true),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: const BoxDecoration(color: Color(0xFF000D26)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.favorite, color: Colors.blueAccent, size: 40),
          const SizedBox(height: 15),
          Text(widget.user.fullName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(widget.user.email, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _drawerTile(IconData icon, String title, int index, {bool isExit = false}) {
    return ListTile(
      leading: Icon(icon, color: isExit ? Colors.redAccent : Colors.white70),
      title: Text(title, style: TextStyle(color: isExit ? Colors.redAccent : Colors.white)),
      onTap: () async {
        if (isExit) {
          await storage.delete(key: 'jwt_token');
          if (mounted) Navigator.pushReplacementNamed(context, '/login');
        } else {
          setState(() => navIndex = index);
          Navigator.pop(context);
        }
      },
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: navIndex,
      onTap: (i) => setState(() => navIndex = i),
      backgroundColor: const Color(0xFF000D26),
      selectedItemColor: Colors.blueAccent,
      unselectedItemColor: Colors.white38,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: "Dash"),
        BottomNavigationBarItem(icon: Icon(Icons.event_available_rounded), label: "Sessions"),
        BottomNavigationBarItem(icon: Icon(Icons.group_rounded), label: "Community"),
        BottomNavigationBarItem(icon: Icon(Icons.person_pin_rounded), label: "Profile"),
      ],
    );
  }
}