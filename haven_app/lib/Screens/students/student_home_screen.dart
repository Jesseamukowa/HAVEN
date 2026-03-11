import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../session/student_session_screen.dart';
import 'mood_checker_screen.dart';
import 'student_resource_screen.dart'; // IMPORTED RESOURCE SCREEN

class StudentHomeScreen extends StatelessWidget {
  final UserModel user;

  const StudentHomeScreen({super.key, required this.user});

  // --- API LOGIC ---

  Future<Map<String, dynamic>> fetchLatestQuote() async {
    try {
      final response = await http.get(
        Uri.parse('http://192.168.100.5:8000/quotes/latest'),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) {
      debugPrint("Quote fetch error: $e");
    }
    return {
      "content": "You are not alone in this journey. Every step forward is progress.",
      "author_name": "Haven Team"
    };
  }

  Future<List<dynamic>> fetchCounselors() async {
    try {
      final response = await http.get(
        Uri.parse('http://192.168.100.5:8000/counsellors'),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) {
      debugPrint("Counsellor fetch error: $e");
    }
    return [];
  }

  Future<List<dynamic>> fetchMoodHistory() async {
    try {
      const storage = FlutterSecureStorage();
      String? token = await storage.read(key: 'jwt_token');
      final response = await http.get(
        Uri.parse('http://192.168.100.5:8000/mood/history'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        List data = jsonDecode(response.body);
        return data.reversed.toList().take(7).toList();
      }
    } catch (e) {
      debugPrint("Mood history error: $e");
    }
    return [];
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) await launchUrl(launchUri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MoodCheckerScreen()),
          );
        },
        backgroundColor: AppTheme.primaryBlue,
        elevation: 4,
        tooltip: "Mood Check",
        child: const Icon(Icons.mood_rounded, color: Colors.white, size: 28),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              backgroundColor: AppTheme.primaryBlue,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Hello, ${user.fullName.split(' ')[0]}! 👋',
                  style: const TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCrisisBanner(),
                  _buildSectionTitle(context, 'Quick Actions'),
                  _buildQuickActions(context),
                  const SizedBox(height: 24),

                  // MOOD TREND CHART
                  _buildMoodChartSection(context),
                  const SizedBox(height: 24),

                  // LATEST MOTIVATION
                  FutureBuilder<Map<String, dynamic>>(
                    future: fetchLatestQuote(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const _QuoteLoadingPlaceholder();
                      }
                      final quote = snapshot.data!;
                      return _buildDynamicQuoteCard(context, quote['content'], quote['author_name']);
                    },
                  ),

                  const SizedBox(height: 24),
                  _buildSectionTitle(context, 'Available Counselors', hasAction: true),

                  // DYNAMIC COUNSELLOR LIST
                  FutureBuilder<List<dynamic>>(
                    future: fetchCounselors(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text("No counsellors available right now."),
                        );
                      }

                      final counsellors = snapshot.data!;
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: counsellors.length > 3 ? 3 : counsellors.length,
                        itemBuilder: (context, index) {
                          final c = counsellors[index];
                          return _CounsellorCard(
                            name: c['full_name'],
                            specialization: c['specialization'] ?? 'Mental Health Expert',
                            isOnline: true,
                            imageUrl: null,
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => StudentSessionsScreen(user: user)));
                            },
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI SECTIONS ---

  Widget _buildMoodChartSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your Mood Trend',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            height: 180,
            padding: const EdgeInsets.fromLTRB(10, 20, 20, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: FutureBuilder<List<dynamic>>(
              future: fetchMoodHistory(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Complete check-ins to see trends", style: TextStyle(color: Colors.grey)));
                }
                final history = snapshot.data!;
                return LineChart(
                  LineChartData(
                    gridData: FlGridData(show: false),
                    titlesData: FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    minY: 1, maxY: 5,
                    lineBarsData: [
                      LineChartBarData(
                        spots: history.asMap().entries.map((e) {
                          return FlSpot(e.key.toDouble(), e.value['mood_score'].toDouble());
                        }).toList(),
                        isCurved: true,
                        color: AppTheme.primaryBlue,
                        barWidth: 4,
                        belowBarData: BarAreaData(show: true, color: AppTheme.primaryBlue.withOpacity(0.1)),
                        dotData: FlDotData(show: true),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCrisisBanner() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.accentRed.withOpacity(0.8), AppTheme.accentOrange],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.crisis_alert_rounded, color: AppTheme.pureWhite, size: 32),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('In Crisis?', style: TextStyle(color: AppTheme.pureWhite, fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Talk to someone now', style: TextStyle(color: AppTheme.pureWhite, fontSize: 14)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _makePhoneCall('0795745018'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.pureWhite,
              foregroundColor: AppTheme.accentRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Call Now'),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicQuoteCard(BuildContext context, String content, String author) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.format_quote_rounded, color: AppTheme.primaryBlue.withOpacity(0.5), size: 40),
          Text(
            content,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: AppTheme.deepBlue,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(width: 20, height: 2, color: AppTheme.primaryBlue.withOpacity(0.3)),
              const SizedBox(width: 8),
              Text(
                author,
                style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, {bool hasAction = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          if (hasAction) TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => StudentSessionsScreen(user: user)));
              },
              child: const Text('View All')
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _QuickActionCard(
            icon: Icons.video_call_rounded,
            title: 'Book Session',
            color: AppTheme.primaryBlue,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => StudentSessionsScreen(user: user))),
          ),
          _QuickActionCard(icon: Icons.forum_rounded, title: 'Community', color: AppTheme.skyBlue, onTap: () {}),
          _QuickActionCard(
              icon: Icons.mood_rounded,
              title: 'Mood Check',
              color: AppTheme.accentOrange,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const MoodCheckerScreen()));
              }
          ),
          _QuickActionCard(
            icon: Icons.article_rounded,
            title: 'Resources',
            color: AppTheme.accentGreen,
            onTap: () {
              // LINKED TO THE NEW RESOURCE SCREEN
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StudentResourceScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

// --- HELPER WIDGETS ---

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({required this.icon, required this.title, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _CounsellorCard extends StatelessWidget {
  final String name;
  final String specialization;
  final bool isOnline;
  final String? imageUrl;
  final VoidCallback onTap;

  const _CounsellorCard({required this.name, required this.specialization, required this.isOnline, required this.imageUrl, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppTheme.primaryBlue,
          child: const Icon(Icons.person, color: Colors.white),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(specialization),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class _QuoteLoadingPlaceholder extends StatelessWidget {
  const _QuoteLoadingPlaceholder();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(16)),
    );
  }
}