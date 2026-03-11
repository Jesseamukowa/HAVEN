import 'package:flutter/material.dart';
// These must match your actual file paths exactly
import 'package:haven_app/models/user_model.dart';
import 'package:haven_app/Screens/counsellor/counsellor_dashboard.dart';
import 'package:haven_app/Screens/auth/login.dart';
import 'package:haven_app/Screens/students/student_dashboard_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // --- AUTH BYPASS START ---
    final dummyUser = UserModel(
      uid: 'dev_counselor_001',
      email: 'counselor@haven.com',
      fullName: 'Dr. Jane Smith',
      role: UserRole.counselor,
      collegeName: 'Maseno University',
      specialization: 'Clinical Psychology',
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
      status: UserStatus.online,
    );

    // FIX: Match this to the class name in counsellor_dashboard.dart
    // If you see a red underline here in VS Code, hover over it
    // to see what classes are actually available.
    return CounsellorDashboard(user: dummyUser);

    // --- AUTH BYPASS END ---
  }
}