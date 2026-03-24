import 'package:auto_ai_diagnistic/Auth%20Screens/verification_code_scree.dart';
 // adjust path if needed
import 'package:flutter/material.dart';

import '../services/forget_password_service.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  static const Color kOrange = Color(0xffFF7B00);
  static const Color kBlue = Color(0xff0EA5FF);
  static const Color kBg = Color(0xff01010D);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // ── API Call ────────────────────────────────────────────────────────────────

  Future<void> _onVerifyPressed() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      _showSnackBar('Please enter your email address.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await ForgotPasswordService.sendOtp(email);

      if (!mounted) return;

      // Navigate to verification screen, passing id & otp from the response
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VerificationCodeScreen(
            userId: response.id,
            otp: response.otp,
            email: email,
          ),
        ),
      );
    } on ForgotPasswordException catch (e) {
      if (!mounted) return;
      _showSnackBar(e.message);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Network error. Please check your connection.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'A'),
        ),
        backgroundColor: kOrange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final h = size.height;
    final w = size.width;
    final wScale = w / 375;
    final hScale = h / 812;
    final tScale = (wScale + hScale) / 2;

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20 * wScale),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16 * hScale),

                // ── Header Row ──────────────────────────────────────
                Row(
                  children: [
                    // Back button — asset image
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Image.asset(
                        'assets/images/privacy.png',
                        height: 50 * wScale,
                        width: 50 * wScale,
                        fit: BoxFit.contain,
                      ),
                    ),

                    SizedBox(width: 35 * wScale),

                    // "Forget" blue
                    Text(
                      'Forget ',
                      style: TextStyle(
                        color: kBlue,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'A',
                        fontSize: 25 * tScale,
                      ),
                    ),

                    // "Password" orange
                    Text(
                      'Password',
                      style: TextStyle(
                        color: kOrange,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'A',
                        fontSize: 25 * tScale,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 60 * hScale),

                // ── Shield Image ─────────────────────────────────────
                Center(
                  child: Image.asset(
                    'assets/images/forget and verification.png',
                    height: 160 * hScale,
                    width: 160 * wScale,
                    fit: BoxFit.contain,
                  ),
                ),

                SizedBox(height: 48 * hScale),

                // ── Title ────────────────────────────────────────────
                Text(
                  'Verify Your Identity',
                  style: TextStyle(
                    fontFamily: 'A',
                    fontWeight: FontWeight.w700,
                    fontSize: 24 * tScale,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: 6 * hScale),

                // ── Subtitle ─────────────────────────────────────────
                Text(
                  'Enter email to find your account',
                  style: TextStyle(
                    fontFamily: 'A',
                    fontWeight: FontWeight.w400,
                    fontSize: 14 * tScale,
                    color: Colors.white.withOpacity(0.70),
                  ),
                ),

                SizedBox(height: 28 * hScale),

                // ── Email Field ──────────────────────────────────────
                CustomPaint(
                  painter: const _LRGradientBorderPainter(),
                  child: TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13 * tScale,
                      fontFamily: 'A',
                    ),
                    cursorColor: kOrange,
                    decoration: InputDecoration(
                      hintText: 'Email Address...',
                      hintStyle: TextStyle(
                        fontFamily: 'A',
                        fontWeight: FontWeight.w400,
                        fontSize: 13 * tScale,
                        color: const Color(0xff646464),
                      ),
                      filled: true,
                      fillColor: Colors.transparent,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 16 * hScale,
                        horizontal: 20 * wScale,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 20 * hScale),

                // ── Verify Button ────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: CustomPaint(
                    painter: const _GradientBorderPainter(),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _onVerifyPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          color: Colors.transparent,
                          gradient: const LinearGradient(
                            colors: [Color(0xffFF7B00), Colors.blue],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: Center(
                          child: _isLoading
                              ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                              : const Text(
                            "Verify",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontFamily: 'A',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 30 * hScale),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Painters ────────────────────────────────────────────────────────────────

class _LRGradientBorderPainter extends CustomPainter {
  const _LRGradientBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(30);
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