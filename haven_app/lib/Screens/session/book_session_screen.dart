import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
// If you have an AuthService or SessionService, import it here
// import '../../services/auth_service.dart';

class BookSessionScreen extends StatefulWidget {
  final UserModel user;

  const BookSessionScreen({super.key, required this.user});

  @override
  State<BookSessionScreen> createState() => _BookSessionScreenState();
}

class _BookSessionScreenState extends State<BookSessionScreen> {
  // Mock function to simulate FastAPI call
  Future<List<UserModel>> _fetchCounselors() async {
    // In production, you'd do: return await authService.getCounselors();
    await Future.delayed(const Duration(seconds: 1)); // Simulate network lag

    return [
      UserModel(
        uid: 'c1',
        email: 'jane@haven.com',
        fullName: 'Dr. Jane Smith',
        role: UserRole.counsellor,
        collegeName: 'Maseno University',
        specialization: 'Clinical Psychology',
        status: UserStatus.online,
        createdAt: DateTime.now(),
        lastSeen: DateTime.now(),
        expertise: ['Anxiety', 'Depression', 'Academic Stress'],
      ),
      UserModel(
        uid: 'c2',
        email: 'john@haven.com',
        fullName: 'Counselor John Doe',
        role: UserRole.counsellor,
        collegeName: 'Maseno University',
        specialization: 'Career Guidance',
        status: UserStatus.away,
        createdAt: DateTime.now(),
        lastSeen: DateTime.now(),
        expertise: ['Career Coaching', 'Time Management'],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Available Counselors'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryBlue,
      ),
      body: FutureBuilder<List<UserModel>>(
        future: _fetchCounselors(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No counselors available right now.'));
          }

          final counselors = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: counselors.length,
            itemBuilder: (context, index) {
              final counselor = counselors[index];
              return _buildCounselorCard(context, counselor);
            },
          );
        },
      ),
    );
  }

  Widget _buildCounselorCard(BuildContext context, UserModel counselor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.lightBlue.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppTheme.lightBlue,
                  child: Text(
                    counselor.fullName[0],
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        counselor.fullName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      Text(
                        counselor.specialization ?? 'General Counselor',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                _buildStatusIndicator(counselor.status),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              "Expertise:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: (counselor.expertise ?? ['General']).map((e) {
                return Chip(
                  label: Text(e, style: const TextStyle(fontSize: 10)),
                  backgroundColor: AppTheme.lightBlue.withOpacity(0.3),
                  side: BorderSide.none,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: Implement actual booking logic
                  _showBookingDialog(context, counselor);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Book Appointment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(UserStatus status) {
    Color color = Colors.grey;
    if (status == UserStatus.online) color = Colors.green;
    if (status == UserStatus.away) color = Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _showBookingDialog(BuildContext context, UserModel counselor) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Book Session with ${counselor.fullName}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text('Select a preferred date and time for your guidance session.'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Confirm Schedule'),
            ),
          ],
        ),
      ),
    );
  }
}
