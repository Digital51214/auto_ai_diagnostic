import 'dart:convert';
import 'package:http/http.dart' as http;

class ForgotPasswordService {
  static const String _baseUrl = 'https://api.autoaidiagnostics.com/api';

  /// Sends a forgot-password request with the given [email].
  ///
  /// Returns a [ForgotPasswordResponse] on success.
  /// Throws a [ForgotPasswordException] on failure.
  static Future<ForgotPasswordResponse> sendOtp(String email) async {
    final uri = Uri.parse('$_baseUrl/forgot-password');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'email': email}),
    );

    final Map<String, dynamic> body = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ForgotPasswordResponse.fromJson(body);
    } else {
      final message = body['message'] ?? 'Something went wrong. Please try again.';
      throw ForgotPasswordException(message);
    }
  }
}

// ── Response Model ────────────────────────────────────────────────────────────

class ForgotPasswordResponse {
  final String message;
  final int id;
  final int otp;

  const ForgotPasswordResponse({
    required this.message,
    required this.id,
    required this.otp,
  });

  factory ForgotPasswordResponse.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordResponse(
      message: json['message'] as String,
      id: json['id'] as int,
      otp: json['otp'] as int,
    );
  }
}

// ── Exception ─────────────────────────────────────────────────────────────────

class ForgotPasswordException implements Exception {
  final String message;
  const ForgotPasswordException(this.message);

  @override
  String toString() => message;
}