import 'dart:convert';
import 'package:http/http.dart' as client;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';

class AuthService {
  final String _baseUrl = 'http://10.0.2.2:8000';
  final _storage = const FlutterSecureStorage();

  // FIX 1: Add the authStateChanges stream for AuthWrapper
  // This allows the app to "listen" for login/logout events
  Stream<String?> get authStateChanges async* {
    String? token = await _storage.read(key: 'jwt_token');
    yield token;
  }

  Future<bool> get isLoggedIn async {
    String? token = await _storage.read(key: 'jwt_token');
    return token != null;
  }

  Future<String?> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
    required String collegeName,
    String? department,
    String? specialization,
    int? yearOfStudy,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'full_name': fullName,
          'role': role.name,
          'college_name': collegeName,
          'department': department,
          'specialization': specialization,
          'year_of_study': yearOfStudy,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['id'].toString();
      } else {
        throw Exception(jsonDecode(response.body)['detail'] ?? 'Sign up failed');
      }
    } catch (e) {
      throw Exception('Sign up failed: $e');
    }
  }

  Future<String?> signInWithEmail({required String email, required String password}) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _storage.write(key: 'jwt_token', value: data['access_token']);
        return data['user_id'].toString();
      } else {
        throw Exception(jsonDecode(response.body)['detail'] ?? 'Invalid credentials');
      }
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  // FIX 2: Add the resetPassword method required by login.dart
  Future<void> resetPassword(String email) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      if (response.statusCode != 200) {
        throw Exception(jsonDecode(response.body)['detail'] ?? 'Reset failed');
      }
    } catch (e) {
      throw Exception('Error resetting password: $e');
    }
  }

  Future<void> signOut() async {
    await _storage.delete(key: 'jwt_token');
  }

  Future<UserModel?> getUserData(String uid) async {
    try {
      String? token = await _storage.read(key: 'jwt_token');
      if (token == null) return null;

      final response = await client.get(
        Uri.parse('$_baseUrl/users/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return UserModel.fromMap(jsonDecode(response.body));
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching user data: $e');
    }
  }
}