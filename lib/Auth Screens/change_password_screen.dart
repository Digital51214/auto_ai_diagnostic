import 'package:flutter/material.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  static const Color kOrange = Color(0xffFF7B00);
  static const Color kBlue = Color(0xff0EA5FF);
  static const Color kBg = Color(0xff01010D);

  Widget _gradientEyeIcon(bool isVisible) {
    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return const LinearGradient(
          colors: [Colors.blue, Color(0xffFF7B00)],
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
    required bool obscureText,
    required VoidCallback onToggle,
    required bool isVisible,
  }) {
    return CustomPaint(
      painter: const _LRGradientBorderPainter(),
      child: TextField(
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
          suffixIcon: IconButton(
            onPressed: onToggle,
            icon: _gradientEyeIcon(isVisible),
          ),
          filled: true,
          fillColor: Colors.transparent,
          isDense: true,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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
    final wScale = size.width / 375;
    final hScale = size.height / 812;
    final tScale = (wScale + hScale) / 2;

    return Scaffold(
      backgroundColor: kBg,
      body: Padding(
        padding: EdgeInsets.only(
          top: 15 * wScale,
          left: 15 * wScale,
          right: 15 * wScale,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [

              // ── Header ──────────────────────────────────────────
              Padding(
                padding: EdgeInsets.only(top: 40 * hScale),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Image.asset(
                        'assets/images/privacy.png',
                        height: 50 * wScale,
                        width: 50 * wScale,
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(width: 30 * wScale),
                    Text(
                      'Change',
                      style: TextStyle(
                        color: kBlue,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'A',
                        fontSize: 25 * tScale,
                      ),
                    ),
                    Text(
                      ' Password',
                      style: TextStyle(
                        color: kOrange,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'A',
                        fontSize: 25 * tScale,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20 * hScale),

              // ── Image ────────────────────────────────────────────
              Image.asset(
                'assets/images/changePassword.png',
                height: 160 * hScale,
                width: 160 * wScale,
              ),

              SizedBox(height: 30 * hScale),

              // ── Title ────────────────────────────────────────────
              Align( alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'Change Password',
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
                        'Enter New Password',
                        style: TextStyle(
                          fontFamily: 'A',
                          fontWeight: FontWeight.w400,
                          fontSize: 14 * tScale,
                          color: Colors.white.withOpacity(0.70),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20 * hScale),

              // ── Password Field ───────────────────────────────────
              _gradientTextField(
                hint: 'Password...',
                obscureText: _obscurePassword,
                isVisible: !_obscurePassword,
                onToggle: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),

              SizedBox(height: 14 * hScale),

              // ── Confirm Password Field ───────────────────────────
              _gradientTextField(
                hint: 'Confirm Password...',
                obscureText: _obscureConfirmPassword,
                isVisible: !_obscureConfirmPassword,
                onToggle: () => setState(
                        () => _obscureConfirmPassword = !_obscureConfirmPassword),
              ),

              SizedBox(height: 24 * hScale),

              // ── Change Button ────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50,
                child: CustomPaint(
                  painter: const _GradientBorderPainter(),
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigator.push(...)
                    },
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
                          colors: [kOrange, Colors.blue],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'Change',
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

              SizedBox(height: 20 * hScale),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Painters ────────────────────────────────────────────────────────────────

// Left → Right gradient border for TextFields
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

// Top → Bottom gradient border for Button
class _GradientBorderPainter extends CustomPainter {
  const _GradientBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(30);
    final rect = Offset.zero & size;
    final rRect = RRect.fromRectAndRadius(rect, radius);

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Colors.blue,Color(0xffFF7B00), ],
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