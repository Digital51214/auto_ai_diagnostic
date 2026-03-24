import 'dart:async';
import 'package:auto_ai_diagnistic/Onboarding_screens/Main_onboarding_screen.dart';
import 'package:auto_ai_diagnistic/bottom_navigation_screen.dart';
import 'package:auto_ai_diagnistic/session/session_manager.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), _checkSession);
  }

  Future<void> _checkSession() async {
    if (!mounted) return;

    final bool loggedIn = await SessionManager.isLoggedIn();

    if (!mounted) return;

    if (loggedIn) {
      // ✅ Session hai → Home, stack bilkul clear
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const BottomNavigationScreen(),
        ),
            (Route<dynamic> route) => false,
      );
    } else {
      // ❌ Session nahi → Onboarding, stack bilkul clear
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const MainOnboardingScreen(),
        ),
            (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/Splash Screen.png"),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}