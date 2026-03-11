import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'Screens/auth_wrapper.dart';
import 'Screens/students/student_dashboard_screen.dart';
import 'Screens/counsellor/counsellor_dashboard.dart';
import 'Screens/auth/login.dart';
import 'models/user_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HavenApp());
}

class HavenApp extends StatelessWidget {
  const HavenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
      ],
      child: MaterialApp(
        title: 'Haven',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,

        // AuthWrapper handles the logic of which screen to show first
        home: const AuthWrapper(),

        routes: {
          '/login': (context) => const LoginScreen(),
          '/home': (context) => StudentDashboard(
            user: UserModel.empty(),
          ),
          '/counsellor_home': (context) => CounsellorDashboard(
            user: UserModel.empty(),
          ),
        },
      ),
    );
  }
}
