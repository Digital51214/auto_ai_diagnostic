import 'package:auto_ai_diagnistic/services/change_passwor_service.dart';
import 'package:flutter/material.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  bool oldHidden = true;
  bool newHidden = true;
  bool confirmHidden = true;
  bool _isLoading = false;

  final oldController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  static const Color kOrange = Color(0xffFF7B00);
  static const Color kBlue = Color(0xff0EA5FF);
  static const Color kBg = Color(0xff01010D);

  @override
  void dispose() {
    oldController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  // ── Validation + API call ──────────────────────────────────────────────
  Future<void> _changePassword() async {
    final currentPassword = oldController.text.trim();
    final newPassword = newController.text.trim();
    final confirmPassword = confirmController.text.trim();

    // Basic validations
    if (currentPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
      _showSnack("All fields are required.", isError: true);
      return;
    }
    if (newPassword.length < 8) {
      _showSnack("New password must be at least 8 characters.", isError: true);
      return;
    }
    if (newPassword != confirmPassword) {
      _showSnack("Passwords do not match.", isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Get user id from session
      final userId = await PasswordService.getUserId();

      // Call API
      final error = await PasswordService.resetPassword(
        userId: userId,
        newPassword: newPassword,
        passwordConfirmation: confirmPassword,
      );

      if (!mounted) return;

      if (error == null) {
        // ✅ Success
        _showSnack("Password updated successfully!", isError: false);
        oldController.clear();
        newController.clear();
        confirmController.clear();
        Future.delayed(
          const Duration(seconds: 1),
              () {
            if (mounted) Navigator.pop(context);
          },
        );
      } else {
        // ❌ API returned error
        _showSnack(error, isError: true);
      }
    } catch (e) {
      if (mounted) _showSnack("Unexpected error: $e", isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontFamily: 'A'),
        ),
        backgroundColor: isError ? Colors.redAccent : kBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _gradientEyeIcon(bool isVisible) {
    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return const LinearGradient(
          colors: [Colors.blue, kOrange],
        ).createShader(bounds);
      },
      child: Icon(
        isVisible ? Icons.visibility : Icons.visibility_off,
        color: Colors.white,
        size: 20,
      ),
    );
  }

  Widget _gradientTextField({
    required String hint,
    required TextEditingController controller,
    required bool obscureText,
    required bool isVisible,
    required VoidCallback onToggle,
  }) {
    return CustomPaint(
      painter: const _LRGradientBorderPainter(),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontFamily: 'A',
        ),
        cursorColor: kOrange,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'A',
            fontWeight: FontWeight.w400,
            fontSize: 13,
            color: Color(0xff646464),
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 14, right: 8),
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Colors.blue, kOrange],
              ).createShader(bounds),
              child: const Icon(Icons.lock_outline, color: Colors.white, size: 18),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 0),
          suffixIcon: IconButton(
            onPressed: onToggle,
            icon: _gradientEyeIcon(isVisible),
          ),
          filled: true,
          fillColor: Colors.transparent,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;
    final wScale = w / 375;
    final hScale = h / 812;
    final tScale = (wScale + hScale) / 2;

    return Scaffold(
      backgroundColor: kBg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              // ── Header ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Image.asset(
                        'assets/images/privacy.png',
                        height: 42 * wScale,
                        width: 42 * wScale,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          "Change ",
                          style: TextStyle(
                            fontSize: 20 * tScale,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'A',
                            color: kBlue,
                          ),
                        ),
                        Text(
                          "Password",
                          style: TextStyle(
                            fontSize: 20 * tScale,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'A',
                            color: kOrange,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const SizedBox(width: 42),
                  ],
                ),
              ),

              SizedBox(height: h * 0.03),

              // ── Image ────────────────────────────────────────────────────
              Image.asset(
                "assets/images/changePassword.png",
                width: w * 0.55,
                height: h * 0.25,
                fit: BoxFit.contain,
              ),

              SizedBox(height: h * 0.03),

              // ── Fields ───────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  children: [
                    // Current Password
                    _gradientTextField(
                      hint: "Current Password...",
                      controller: oldController,
                      obscureText: oldHidden,
                      isVisible: !oldHidden,
                      onToggle: () => setState(() => oldHidden = !oldHidden),
                    ),
                    SizedBox(height: 14 * hScale),

                    // New Password
                    _gradientTextField(
                      hint: "New Password...",
                      controller: newController,
                      obscureText: newHidden,
                      isVisible: !newHidden,
                      onToggle: () => setState(() => newHidden = !newHidden),
                    ),
                    SizedBox(height: 14 * hScale),

                    // Confirm New Password
                    _gradientTextField(
                      hint: "Confirm New Password...",
                      controller: confirmController,
                      obscureText: confirmHidden,
                      isVisible: !confirmHidden,
                      onToggle: () => setState(() => confirmHidden = !confirmHidden),
                    ),
                  ],
                ),
              ),

              SizedBox(height: h * 0.04),

              // ── Update Password Button ───────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: const _GradientBorderPainter(),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _changePassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: LinearGradient(
                            colors: _isLoading
                                ? [Colors.grey.shade700, Colors.grey.shade600]
                                : [kOrange, Colors.blue],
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
                            "Update Password",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'A',
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Painters ─────────────────────────────────────────────────────────────────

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