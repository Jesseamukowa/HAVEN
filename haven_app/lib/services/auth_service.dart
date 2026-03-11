import 'dart:convert';
import 'package:http/http.dart' as client;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';

class AuthService {
  // Update this to your CURRENT Hotspot IP (e.g., 192.168.43.x)
  final String _baseUrl = 'http://192.168.100.5:8000';
  final _storage = const FlutterSecureStorage();

  // --- SIGN UP ---
  Future<String?> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
    // ADD THESE NEW REQUIRED PARAMETERS
    required String collegeName,
    String? department,
    int? yearOfStudy,
    String? specialization,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'full_name': fullName,
          'role': role.name.toLowerCase(), // 'student' or 'counsellor'
          'college_name': collegeName,     // MUST match FastAPI 'college_name'
          'department': department,
          'year_of_study': yearOfStudy,   // Sent as an actual INT, not String
          'specialization': specialization,
        }),
      );

      if (response.statusCode == 200) {
        return "success";
      } else {
        // This will now show you the EXACT field that failed (e.g., "college_name missing")
        final error = jsonDecode(response.body);
        String details = "";
        if (error['detail'] is List) {
          details = (error['detail'] as List).map((e) => e['msg']).join(", ");
        } else {
          details = error['detail'] ?? 'Sign up failed';
        }
        throw Exception(details);
      }
    } catch (e) {
      throw Exception('Connection Error: $e');
    }
  }

  // --- SIGN IN ---
  Future<Map<String, dynamic>?> signInWithEmail({
    required String email,
    required String password
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _storage.write(key: 'jwt_token', value: data['access_token']);
        return data;
      } else {
        throw Exception('Invalid email or password');
      }
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  // --- FETCH CURRENT USER ---
  Future<UserModel?> getUserData() async {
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
      return null;
    }
  }

  Future<void> signOut() async {
    await _storage.delete(key: 'jwt_token');
  }
}