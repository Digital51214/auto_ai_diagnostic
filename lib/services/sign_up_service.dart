import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SignUpService {
  static const String _baseUrl = 'https://api.autoaidiagnostics.com/api';

  /// Register a new user
  /// Returns a Map with 'success', 'message', and optionally 'user' keys
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final url = Uri.parse('$_baseUrl/register');

    debugPrint('📤 [SignUpService] Sending register request...');
    debugPrint('👤 Name: $name');
    debugPrint('📧 Email: $email');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );

      debugPrint('📥 [SignUpService] Status Code: ${response.statusCode}');
      debugPrint('📥 [SignUpService] Response Body: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ [SignUpService] Registration successful!');
        return {
          'success': true,
          'message': 'Registration successful',
          'user': responseData['user'],
        };
      } else {
        final errorMessage = responseData['message'] ??
            responseData['error'] ??
            'Registration failed. Please try again.';
        debugPrint('❌ [SignUpService] Error: $errorMessage');
        return {
          'success': false,
          'message': errorMessage,
        };
      }
    } catch (e) {
      debugPrint('🔥 [SignUpService] Exception: $e');
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.',
      };
    }
  }
}