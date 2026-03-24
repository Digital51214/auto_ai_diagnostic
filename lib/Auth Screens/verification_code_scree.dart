import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'change_password_screen.dart';

class VerificationCodeScreen extends StatefulWidget {
  const VerificationCodeScreen({super.key, required int userId, required int otp, required String email});

  @override
  State<VerificationCodeScreen> createState() => _VerificationCodeScreenState();
}

class _VerificationCodeScreenState extends State<VerificationCodeScreen> {
  final List<TextEditingController> _controllers =
  List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  static const Color kOrange = Color(0xffFF7B00);
  static const Color kBlue = Color(0xff0EA5FF);
  static const Color kBg = Color(0xff01010D);

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    super.dispose();
  }

  void _onChanged(String value, int index) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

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

                    // "Verification" blue
                    Text(
                      'Verification ',
                      style: TextStyle(
                        color: kBlue,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'A',
                        fontSize: 25 * tScale,
                      ),
                    ),

                    // "code" orange
                    Text(
                      'code',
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
                  'Enter Code',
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
                  'Enter Code to Enter into Your Account!',
                  style: TextStyle(
                    fontFamily: 'A',
                    fontWeight: FontWeight.w400,
                    fontSize: 14 * tScale,
                    color: Colors.white.withOpacity(0.70),
                  ),
                ),

                SizedBox(height: 28 * hScale),

                // ── 6 OTP Boxes ──────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (index) {
                    final boxSize = (w - 40 * wScale - 5 * 10 * wScale) / 6;
                    return SizedBox(
                      width: boxSize,
                      height: boxSize,
                      child: CustomPaint(
                        painter: const _LRGradientBorderPainter(),
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18 * tScale,
                            fontFamily: 'A',
                            fontWeight: FontWeight.w700,
                          ),
                          cursorColor: kOrange,
                          onChanged: (value) => _onChanged(value, index),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: Colors.transparent,
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 14 * hScale,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                SizedBox(height: 20 * hScale),

                // ── Verify Button ────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: CustomPaint(
                    painter: const _GradientBorderPainter(),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ChangePassword()),
                        );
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
                            colors: [Color(0xffFF7B00), Colors.blue],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: const Center(
                          child: Text(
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
    const radius = Radius.circular(12);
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

// Top → Bottom gradient border painter for Verify button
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