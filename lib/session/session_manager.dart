import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  // ── Keys ────────────────────────────────────────────
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserId = 'user_id';
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserProfile = 'user_profile_picture';
  static const String _keyUserData = 'user_data';
  static const String _keyToken = 'auth_token';
  static const String _keyProfileImagePath = 'profile_image_path';

  // ══════════════════════════════════════════════════════
  // ── SAVE SESSION (Login ke waqt use karo) ────────────
  // ══════════════════════════════════════════════════════
  static Future<void> saveSession(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();

    // ── Token logic — naya aaya toh naya, warna purana bachao ──
    final priorToken = prefs.getString(_keyToken) ?? '';
    final newToken = (user['token'] ?? '').toString().trim();
    final finalToken = newToken.isNotEmpty ? newToken : priorToken;

    if (finalToken.isEmpty) {
      debugPrint('⚠️ [SessionManager] WARNING: Token empty during saveSession!');
    }

    final userId = user['id'] is int
        ? user['id'] as int
        : int.tryParse(user['id'].toString()) ?? 0;

    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setInt(_keyUserId, userId);
    await prefs.setString(_keyUserName, (user['name'] ?? '').toString().trim());
    await prefs.setString(_keyUserEmail, (user['email'] ?? '').toString().trim());
    await prefs.setString(_keyUserProfile, (user['profile_picture'] ?? '').toString());
    await prefs.setString(_keyToken, finalToken);

    // ── Full user data JSON mein save karo ──
    final userToSave = {
      ...user,
      'id': userId,
      'token': finalToken,
      'name': (user['name'] ?? '').toString().trim(),
      'email': (user['email'] ?? '').toString().trim(),
      'profile_picture': (user['profile_picture'] ?? '').toString(),
    };
    await prefs.setString(_keyUserData, jsonEncode(userToSave));

    debugPrint('✅ [SessionManager] saveSession complete');
    debugPrint('   👤 Name   : ${userToSave['name']}');
    debugPrint('   📧 Email  : ${userToSave['email']}');
    debugPrint('   🆔 ID     : ${userToSave['id']}');
    debugPrint('   🔑 Token  : "${finalToken.isEmpty ? "EMPTY ❌" : "OK ✅"}"');
  }

  // ══════════════════════════════════════════════════════
  // ── UPDATE SESSION (Profile update ke waqt use karo) ─
  // ══════════════════════════════════════════════════════
  static Future<void> updateSession(Map<String, dynamic> updatedFields) async {
    final prefs = await SharedPreferences.getInstance();

    // ── Step 1: Current data lo ──
    final currentData = await getUserData() ?? {};

    // ── Step 2: Token safely bachao ──
    final savedToken = prefs.getString(_keyToken) ?? '';
    final incomingToken = (updatedFields['token'] ?? '').toString().trim();
    final finalToken = incomingToken.isNotEmpty ? incomingToken : savedToken;

    if (finalToken.isEmpty) {
      debugPrint('⚠️ [SessionManager] WARNING: Token empty during updateSession!');
    }

    // ── Step 3: Merge karo — token explicitly override ──
    final merged = <String, dynamic>{
      ...currentData,
      ...updatedFields,
      'token': finalToken,
    };

    // ── Step 4: Save karo ──
    await saveSession(merged);

    debugPrint('🔄 [SessionManager] updateSession complete');
    debugPrint('   🔑 Final Token: "${finalToken.isEmpty ? "EMPTY ❌" : "OK ✅"}"');
  }

  // ══════════════════════════════════════════════════════
  // ── PROFILE IMAGE PATH ────────────────────────────────
  // ══════════════════════════════════════════════════════
  static Future<void> saveProfileImagePath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProfileImagePath, path.trim());
    debugPrint('🖼️ [SessionManager] Profile image path saved: $path');
  }

  static Future<String> getProfileImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_keyProfileImagePath) ?? '';
    debugPrint('🖼️ [SessionManager] Profile image path: "${path.isEmpty ? "none" : path}"');
    return path;
  }

  static Future<void> clearProfileImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyProfileImagePath);
    debugPrint('🖼️ [SessionManager] Profile image path cleared');
  }

  // ══════════════════════════════════════════════════════
  // ── GETTERS ───────────────────────────────────────────
  // ══════════════════════════════════════════════════════
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUserData);
    if (raw == null || raw.isEmpty) {
      debugPrint('⚠️ [SessionManager] getUserData: No data found');
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      return Map<String, dynamic>.from(decoded);
    } catch (e) {
      debugPrint('❌ [SessionManager] getUserData JSON parse error: $e');
      return null;
    }
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    debugPrint('🔐 [SessionManager] isLoggedIn: $loggedIn');
    return loggedIn;
  }

  static Future<int> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_keyUserId) ?? 0;
    debugPrint('🆔 [SessionManager] getUserId: $id');
    return id;
  }

  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName) ?? '';
  }

  static Future<String> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail) ?? '';
  }

  static Future<String> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserProfile) ?? '';
  }

  static Future<String> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyToken) ?? '';
    debugPrint('🔑 [SessionManager] getToken: "${token.isEmpty ? "EMPTY ❌" : "OK ✅"}"');
    return token;
  }

  // ── Token valid hai ya nahi (empty check) ──
  static Future<bool> hasValidToken() async {
    final token = await getToken();
    return token.isNotEmpty;
  }

  // ══════════════════════════════════════════════════════
  // ── CLEAR SESSION (Logout) ────────────────────────────
  // ══════════════════════════════════════════════════════
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    debugPrint('🗑️ [SessionManager] Session cleared — user logged out');
  }

  // ── Sirf token clear karo (force re-login) ──
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);

    // user_data mein se bhi token hataao
    final currentData = await getUserData();
    if (currentData != null) {
      currentData.remove('token');
      await prefs.setString(_keyUserData, jsonEncode(currentData));
    }
    debugPrint('🔑 [SessionManager] Token cleared');
  }

  // ══════════════════════════════════════════════════════
  // ── DEBUG — Saari session info print karo ────────────
  // ══════════════════════════════════════════════════════
  static Future<void> debugPrintAll() async {
    final prefs = await SharedPreferences.getInstance();
    debugPrint('═══════════════════════════════════════');
    debugPrint('🗂️  SESSION DEBUG DUMP');
    debugPrint('   isLoggedIn : ${prefs.getBool(_keyIsLoggedIn)}');
    debugPrint('   userId     : ${prefs.getInt(_keyUserId)}');
    debugPrint('   userName   : ${prefs.getString(_keyUserName)}');
    debugPrint('   userEmail  : ${prefs.getString(_keyUserEmail)}');
    debugPrint('   token      : "${(prefs.getString(_keyToken) ?? '').isEmpty ? "EMPTY ❌" : "OK ✅"}"');
    debugPrint('   imagePath  : ${prefs.getString(_keyProfileImagePath)}');
    debugPrint('═══════════════════════════════════════');
  }
}