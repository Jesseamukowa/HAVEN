import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'Screens/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase and catch errors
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
        // Wrap AuthWrapper with a Scaffold to ensure it has a visible UI
        home: const Scaffold(
          body: AuthWrapper(),
        ),
      ),
    );
  }
}