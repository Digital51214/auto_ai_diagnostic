import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PasswordService {
  static const String _baseUrl = 'https://api.autoaidiagnostics.com/api';

  /// Reset / Change password
  /// Returns null on success, or an error message string on failure.
  static Future<String?> resetPassword({
    required int userId,
    required String newPassword,
    required String passwordConfirmation,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token') ?? '';

      final response = await http.post(
        Uri.parse('$_baseUrl/reset-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "id": userId,
          "password": newPassword,
          "password_confirmation": passwordConfirmation,
        }),
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        // ── Update session / SharedPreferences ──────────────────────────
        await prefs.setString('user_password', newPassword);
        // If the API returns a new token, store it too
        if (data.containsKey('token')) {
          await prefs.setString('auth_token', data['token'] as String);
        }
        return null; // success
      } else {
        final msg = data['message'] as String? ??
            data['error'] as String? ??
            'Something went wrong.';
        return msg;
      }
    } catch (e) {
      return 'Network error: ${e.toString()}';
    }
  }

  /// Helper: get stored user id
  static Future<int> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id') ?? 2; // fallback to 2 for demo
  }
}