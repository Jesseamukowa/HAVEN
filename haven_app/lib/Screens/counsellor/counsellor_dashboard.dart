import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:haven_app/models/user_model.dart';
import 'dart:ui';
import 'counsellor_session.dart';
import 'counsellor_community.dart'; // Import your new community screen
import 'counsellor_profile.dart';

class CounsellorDashboard extends StatefulWidget {
  final UserModel user;

  const CounsellorDashboard({super.key, required this.user});

  @override
  State<CounsellorDashboard> createState() => _CounsellorDashboardState();
}

class _CounsellorDashboardState extends State<CounsellorDashboard> {
  int navIndex = 0;

  // Logic to switch between views
  Widget _getBodyView() {
    switch (navIndex) {
      case 0:
        return _buildMainDashboard();
      case 1:
        return SessionsScreen(user: widget.user);
      case 2:
      // NAVIGATE TO COMMUNITY: Passing the user for moderation rights
        return CommunityScreen(user: widget.user);
      case 3:
        return CounselorProfileScreen(user: widget.user);
      default:
        return _buildMainDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: false, // Solid nav doesn't need extension
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF002366),
        elevation: 0,
        title: const Text("Haven"),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.notifications_none),
          )
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF002366), Color(0xFF0047AB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _getBodyView(),
      ),
      bottomNavigationBar: _buildSolidBottomNav(),
    );
  }

  // --- MAIN DASHBOARD VIEW ---
  Widget _buildMainDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _profileHeader(),
          const SizedBox(height: 25),
          _trendChart(),
          const SizedBox(height: 25),
          _appointmentsSection(),
          const SizedBox(height: 25),
          _communitySection(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildProfileView() {
    return const Center(
      child: Text("Professional Profile Settings",
          style: TextStyle(color: Colors.white, fontSize: 18)),
    );
  }

  // --- UI COMPONENTS ---

  Widget _profileHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(blurRadius: 15, color: Colors.black12)],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFF0047AB).withOpacity(0.1),
            child: Text(
              widget.user.fullName[0].toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Welcome back", style: TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(
                  widget.user.fullName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF002366)),
                ),
                Text(widget.user.specialization ?? "Professional Counsellor",
                    style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _trendChart() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Student Concern Trends", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(value: 50, title: "Stress", radius: 55, color: const Color(0xFFFF6B6B), titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  PieChartSectionData(value: 30, title: "Academic", radius: 55, color: const Color(0xFF4ECDC4), titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  PieChartSectionData(value: 20, title: "Social", radius: 55, color: const Color(0xFFC7A6FF), titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
        const Text("Pending Appointments", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
        const SizedBox(height: 15),
        SizedBox(
          height: 160,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _appointmentCard("John Mwangi", "Stress", "3:30 PM"),
              _appointmentCard("Sarah Kim", "Academic", "4:10 PM"),
              _appointmentCard("Daniel Lee", "Social", "5:00 PM"),
            ],
          ),
        )
      ],
    );
  }

  Widget _appointmentCard(String name, String concern, String time) {
    return Container(
      width: 230,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          Text("Concern: $concern", style: const TextStyle(fontSize: 13)),
          Text("Time: $time", style: const TextStyle(fontSize: 13)),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0047AB)),
                  onPressed: () => setState(() => navIndex = 1),
                  child: const Text("Accept", style: TextStyle(fontSize: 12, color: Colors.white)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text("Reject", style: TextStyle(fontSize: 12)),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _communitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Community", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
        const SizedBox(height: 15),
        Row(
          children: [
            // Quick-Navigate to Community Tab
            Expanded(child: _communityCard(Icons.forum, "Discussions", 2)),
            const SizedBox(width: 14),
            Expanded(child: _communityCard(Icons.campaign, "Announcements", 2)),
          ],
        )
      ],
    );
  }

  Widget _communityCard(IconData icon, String label, int targetIndex) {
    return GestureDetector(
      onTap: () => setState(() => navIndex = targetIndex),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Column(
          children: [
            Icon(icon, size: 32, color: const Color(0xFF0047AB)),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  // --- SOLID NAVIGATION ---
  Widget _buildSolidBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF001540),
        border: Border(top: BorderSide(color: Colors.white10, width: 0.5)),
      ),
      child: BottomNavigationBar(
        currentIndex: navIndex,
        onTap: (i) => setState(() => navIndex = i),
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white54,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Dashboard"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: "Sessions"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Community"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF002366),
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF001540)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.favorite, color: Colors.white, size: 40),
                const SizedBox(height: 10),
                const Text("Haven Admin", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                Text(widget.user.email, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          _drawerItem(Icons.dashboard, "Main Dashboard", 0),
          _drawerItem(Icons.analytics, "System Analytics", 0),
          _drawerItem(Icons.calendar_month, "All Appointments", 1),
          _drawerItem(Icons.notifications_active, "Send Broadcast", 2),
          const Divider(color: Colors.white24),
          _drawerItem(Icons.settings, "Settings", 3),
          _drawerItem(Icons.logout, "Logout", 0),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, int index) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      onTap: () {
        setState(() => navIndex = index);
        Navigator.pop(context);
      },
    );
  }
}