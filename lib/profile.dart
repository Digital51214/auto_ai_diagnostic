import 'dart:io';
import 'package:auto_ai_diagnistic/Auth%20Screens/sign_in_screen.dart';
import 'package:auto_ai_diagnistic/session/session_manager.dart';
import 'package:flutter/material.dart';

import 'change_password.dart';
import 'edit_profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool showDeleteMsg = false;

  String _fullName = '';
  String _email = '';
  String _profileImagePath = '';

  static const Color kOrange = Color(0xffFF7B00);
  static const Color kBlue = Color(0xff0EA5FF);
  static const Color kBg = Color(0xff01010D);

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final name = await SessionManager.getUserName();
    final email = await SessionManager.getUserEmail();
    final imagePath = await SessionManager.getProfileImagePath();
    setState(() {
      _fullName = name;
      _email = email;
      _profileImagePath = imagePath;
    });
  }

  // ── Avatar Builder ────────────────────────────────────────────────────────
  Widget _buildAvatar(double w) {
    return CustomPaint(
      painter: _CircleGradientBorderPainter(),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: ClipOval(
          child: _profileImagePath.isNotEmpty
          // ✅ User ne image pick ki hai — wo dikhao
              ? Image.file(
            File(_profileImagePath),
            width: w * 0.28,
            height: w * 0.28,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _defaultPic(w),
          )
          // ✅ Koi image nahi — default assets wali pic dikhao
              : _defaultPic(w),
        ),
      ),
    );
  }

  // ── Default Pic (assets/images/profile.png) ───────────────────────────────
  Widget _defaultPic(double w) {
    return Image.asset(
      'assets/images/profile.png',
      width: w * 0.28,
      height: w * 0.28,
      fit: BoxFit.cover,
      // ✅ Agar asset bhi na mile to initial fallback
      errorBuilder: (_, __, ___) => _initialAvatar(w),
    );
  }

  // ── Initial Avatar (last fallback) ───────────────────────────────────────
  Widget _initialAvatar(double w) {
    return Container(
      width: w * 0.28,
      height: w * 0.28,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue, kOrange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          _fullName.isNotEmpty ? _fullName[0].toUpperCase() : '?',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontFamily: 'A',
            fontSize: w * 0.10,
          ),
        ),
      ),
    );
  }

  // ── Logout Dialog ─────────────────────────────────────────────────────────
  void _showLogoutDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7),
      transitionDuration: const Duration(milliseconds: 350),
      transitionBuilder: (context, anim, _, child) {
        final curved =
        CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1.0).animate(curved),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(parent: anim, curve: Curves.easeOut),
            ),
            child: child,
          ),
        );
      },
      pageBuilder: (context, _, __) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              decoration: BoxDecoration(
                color: const Color(0xff0D0D1A),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 40,
                    offset: const Offset(0, 20),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue.withOpacity(0.15),
                          kOrange.withOpacity(0.15),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(
                        color: kOrange.withOpacity(0.4),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Colors.blue, kOrange],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        "Log",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'A',
                          color: kBlue,
                        ),
                      ),
                      Text(
                        "out",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'A',
                          color: kOrange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Are you sure you want to logout\nfrom your account?",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'A',
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.55),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: CustomPaint(
                      painter: const _GradientBorderPainter(),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () async {
                          Navigator.pop(context);
                          await SessionManager.clearSession();
                          if (!mounted) return;
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const SignIn()),
                                (route) => false,
                          );
                        },
                        child: Ink(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: const LinearGradient(
                              colors: [kOrange, Colors.blue],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              "Yes, Logout",
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: 'A',
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: CustomPaint(
                      painter: const _LRGradientBorderPainter(),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          "No, Stay",
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'A',
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: h * 0.02),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: h * 0.01),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: w * 0.06),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          "My ",
                          style: TextStyle(
                            fontSize: w * 0.065,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'A',
                            color: kBlue,
                          ),
                        ),
                        Text(
                          "Profile",
                          style: TextStyle(
                            fontSize: w * 0.065,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'A',
                            color: kOrange,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => _showLogoutDialog(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: kOrange.withOpacity(0.5),
                            width: 1.2,
                          ),
                          color: kOrange.withOpacity(0.07),
                        ),
                        child: Row(
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) =>
                                  const LinearGradient(
                                    colors: [Colors.blue, kOrange],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(bounds),
                              child: const Icon(
                                Icons.logout_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 5),
                            ShaderMask(
                              shaderCallback: (bounds) =>
                                  const LinearGradient(
                                    colors: [Colors.blue, kOrange],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ).createShader(bounds),
                              child: const Text(
                                "Logout",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'A',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: h * 0.04),

              Center(
                child: Column(
                  children: [

                    // ✅ Avatar — default ya user ki picked image
                    _buildAvatar(w),

                    SizedBox(height: h * 0.015),

                    Text(
                      _fullName.isNotEmpty ? _fullName : 'Loading...',
                      style: TextStyle(
                        fontSize: w * 0.055,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'A',
                        color: Colors.white,
                      ),
                    ),

                    Text(
                      _email.isNotEmpty ? _email : 'Loading...',
                      style: TextStyle(
                        fontSize: w * 0.04,
                        fontFamily: 'A',
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),

                    SizedBox(height: h * 0.025),

                    SizedBox(
                      width: w * 0.60,
                      height: h * 0.060,
                      child: CustomPaint(
                        painter: const _GradientBorderPainter(),
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final updated = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                const EditProfileScreen(),
                              ),
                            );
                            // ✅ Wapas aane par image bhi refresh hogi
                            if (updated == true) _loadUserData();
                          },
                          icon: const Icon(
                            Icons.mode_edit_outline_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                          label: const Text(
                            "Edit Profile",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'A',
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: h * 0.025),

                    _buildMenuTile(
                      w,
                      icon: Icons.lock_outline,
                      title: "Change Password",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ChangePasswordScreen(),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: h * 0.015),

                    GestureDetector(
                      onTap: () {
                        _showConfirmDialog(
                          context: context,
                          onYes: () async {
                            setState(() => showDeleteMsg = true);
                            await Future.delayed(const Duration(seconds: 3));
                            if (mounted) {
                              setState(() => showDeleteMsg = false);
                            }
                          },
                        );
                      },
                      child: _redBorderButton(w, "Delete Account"),
                    ),

                    if (showDeleteMsg)
                      _successMessage(w, "Your account was deleted!"),

                    SizedBox(height: h * 0.02),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuTile(
      double w, {
        required IconData icon,
        required String title,
        required VoidCallback onTap,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: const _LRGradientBorderPainter(),
        child: Container(
          width: w * 0.9,
          height: w * 0.16,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.transparent,
          ),
          padding: EdgeInsets.symmetric(horizontal: w * 0.05),
          child: Row(
            children: [
              CustomPaint(
                painter: _CircleGradientBorderPainter(),
                child: SizedBox(
                  width: w * 0.11,
                  height: w * 0.11,
                  child: Center(
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Colors.blue, kOrange],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: Icon(icon, color: Colors.white, size: w * 0.06),
                    ),
                  ),
                ),
              ),
              SizedBox(width: w * 0.05),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'A',
                    fontSize: w * 0.038,
                    color: Colors.white,
                  ),
                ),
              ),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.blue, kOrange],
                ).createShader(bounds),
                child: Icon(Icons.arrow_forward_ios,
                    size: w * 0.04, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _redBorderButton(double w, String text) {
    return Container(
      width: w * 0.9,
      height: w * 0.13,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFE43B4F), width: 1.5),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'A',
            fontSize: w * 0.038,
            color: const Color(0xFFE43B4F),
          ),
        ),
      ),
    );
  }

  Widget _successMessage(double w, String text) {
    return Padding(
      padding: EdgeInsets.only(top: w * 0.02),
      child: Container(
        width: w * 0.9,
        height: w * 0.10,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.blue, kOrange],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontFamily: 'A',
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  void _showConfirmDialog({
    required BuildContext context,
    required VoidCallback onYes,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7),
      transitionDuration: const Duration(milliseconds: 350),
      transitionBuilder: (context, anim, _, child) {
        final curved =
        CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1.0).animate(curved),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(parent: anim, curve: Curves.easeOut),
            ),
            child: child,
          ),
        );
      },
      pageBuilder: (context, _, __) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              decoration: BoxDecoration(
                color: const Color(0xff0D0D1A),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 40,
                    offset: const Offset(0, 20),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: const Color(0xFFE43B4F).withOpacity(0.4),
                          width: 1.5),
                      color: const Color(0xFFE43B4F).withOpacity(0.12),
                    ),
                    child: const Center(
                      child: Icon(Icons.delete_outline_rounded,
                          color: Color(0xFFE43B4F), size: 32),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Delete Account",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'A',
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "This action is permanent and cannot be undone. All your data will be lost.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'A',
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.55),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE43B4F),
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        onYes();
                      },
                      child: const Text(
                        "Yes, Delete Account",
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'A',
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: CustomPaint(
                      painter: const _GradientBorderPainter(),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          "Cancel",
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'A',
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Painters ────────────────────────────────────────────────────────────────
class _CircleGradientBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Colors.blue, Color(0xffFF7B00)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawCircle(center, radius - 1, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LRGradientBorderPainter extends CustomPainter {
  const _LRGradientBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(20);
    final rect = Offset.zero & size;
    final rRect = RRect.fromRectAndRadius(rect, radius);
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Colors.blue, Color(0xffFF7B00)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GradientBorderPainter extends CustomPainter {
  const _GradientBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(30);
    final rect = Offset.zero & size;
    final rRect = RRect.fromRectAndRadius(rect, radius);
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xffFF7B00), Colors.blue],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}