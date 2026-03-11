import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:haven_app/services/auth_service.dart';
import 'package:haven_app/models/user_model.dart';
import 'package:haven_app/Screens/counsellor/counsellor_dashboard.dart';
import 'package:haven_app/Screens/auth/login.dart';
import 'package:haven_app/Screens/students/student_dashboard_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // We use listen: false because we only need to trigger the future once
    final authService = Provider.of<AuthService>(context, listen: false);

    return FutureBuilder<UserModel?>(
      future: authService.getUserData(),
      builder: (context, snapshot) {
        // 1. Loading State
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // 2. Error State (Optional but recommended)
        if (snapshot.hasError) {
          return const LoginScreen();
        }

        // 3. Not Logged In State
        if (!snapshot.hasData || snapshot.data == null) {
          return const LoginScreen();
        }

        // 4. Role-Based Navigation
        final user = snapshot.data!;

        // Check if the backend returned 'counsellor' or 'student'
        if (user.role == UserRole.counsellor) {
          return CounsellorDashboard(user: user);
        } else {
          return StudentDashboard(user: user);
        }
      },
    );
  }
}
