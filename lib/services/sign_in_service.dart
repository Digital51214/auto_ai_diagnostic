import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SignInService {
  static const String _baseUrl = 'https://api.autoaidiagnostics.com/api';

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$_baseUrl/login');

    debugPrint('📤 [SignInService] Sending login request...');
    debugPrint('📧 Email: $email');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      debugPrint('📥 [SignInService] Status Code: ${response.statusCode}');
      debugPrint('📥 [SignInService] Response Body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = responseData['token'] ??
            responseData['access_token'] ??
            responseData['user']?['token'] ??
            responseData['user']?['access_token'] ?? '';

        debugPrint('🔑 [SignInService] Token: "${token.isEmpty ? "EMPTY — backend se nahi aaya" : "OK"}"');
        debugPrint('✅ [SignInService] Login successful!');

        return {
          'success': true,
          'message': 'Login successful',
          'token': token,
          'user': responseData['user'],
        };
      } else {
        final errorMessage = responseData['message'] ??
            responseData['error'] ??
            'Login failed. Please try again.';
        debugPrint('❌ [SignInService] Error: $errorMessage');
        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      debugPrint('🔥 [SignInService] Exception: $e');
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    }
  }
}