import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import 'package:auto_ai_diagnistic/session/session_manager.dart';

class ProfileService {
  static const String _baseUrl = 'https://api.autoaidiagnostics.com/api';

  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    File? profileImage,           // will convert to base64 if present
    String email = '',
  }) async {
    try {
      final userId = await SessionManager.getUserId();
      final token = await SessionManager.getToken();

      debugPrint('🆔 User ID: $userId');
      debugPrint('🔑 Token: ${token.isEmpty ? "EMPTY ❌" : "OK ✅"}');

      if (token.isEmpty) {
        return {'success': false, 'message': 'Session expired. Please login again.'};
      }

      String? base64Image;
      if (profileImage != null) {
        final bytes = await profileImage.readAsBytes();
        base64Image = base64Encode(bytes);
        debugPrint('📸 Base64 generated (length: ${base64Image.length})');
      }

      final body = jsonEncode({
        'id': userId,
        'name': name.trim(),
        if (email.isNotEmpty) 'email': email.trim(),
        if (base64Image != null) 'profile_picture': 'data:image/jpeg;base64,$base64Image', // jpeg ya png – adjust if needed
      });

      debugPrint('📤 Request body (partial): ${body.substring(0, body.length > 300 ? 300 : body.length)}...');

      final response = await http.post(
        Uri.parse('$_baseUrl/profile/update'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body,
      );

      debugPrint('📡 Status: ${response.statusCode}');
      debugPrint('📦 Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final updatedUser = data['user'] as Map<String, dynamic>? ?? {};

        final newToken = (data['token'] ?? '').toString().trim();
        final finalToken = newToken.isNotEmpty ? newToken : token;

        await SessionManager.updateSession({
          'id': updatedUser['id']?.toString() ?? userId,
          'name': updatedUser['name'] ?? name.trim(),
          'email': updatedUser['email'] ?? email.trim(),
          'profile_picture': updatedUser['profile_picture'] ?? '',
          'token': finalToken,
        });

        return {
          'success': true,
          'message': data['message'] ?? 'Profile updated successfully',
        };
      } else if (response.statusCode == 401) {
        await SessionManager.clearSession();
        return {'success': false, 'message': 'Session expired. Please login again.'};
      } else {
        final msg = data['message'] ?? 'Update failed (status ${response.statusCode})';
        return {'success': false, 'message': msg};
      }
    } catch (e, stack) {
      debugPrint('❌ Exception: $e\n$stack');
      return {'success': false, 'message': 'Network error or invalid request'};
    }
  }
}