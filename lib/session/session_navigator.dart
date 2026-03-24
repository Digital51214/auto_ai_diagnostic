// ============================================================
// session_navigator.dart
//
// Yeh file 2 kaam karti hai:
//
// 1. navigateToHome()     — Login success ke baad call karo
//                           Stack clear hoga, BottomNav show hoga
//                           Back dabne par app exit
//
// 2. handleSessionExpired() — Token expire ya 401 aane par call karo
//                              Stack clear hoga, Login show hoga
//                              Re-login ke baad back = app exit
// ============================================================

import 'package:auto_ai_diagnistic/Auth%20Screens/sign_up_screen.dart';
import 'package:auto_ai_diagnistic/bottom_navigation_screen.dart';
import 'package:auto_ai_diagnistic/session/session_manager.dart';
import 'package:flutter/material.dart';

class SessionNavigator {

  // ✅ Login success ke baad yeh call karo
  static void navigateToHome(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const BottomNavigationScreen(),
      ),
          (Route<dynamic> route) => false, // pura stack clear
    );
  }

  // ✅ Session expire / 401 aane par yeh call karo
  static Future<void> handleSessionExpired(BuildContext context) async {
    // Pehle session clear karo
    await SessionManager.clearSession();

    if (!context.mounted) return;

    // Login screen par le jao — stack clear
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const SignUp(),
      ),
          (Route<dynamic> route) => false,
    );
  }
}