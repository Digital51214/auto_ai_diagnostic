import 'package:auto_ai_diagnistic/Auth%20Screens/forget_password.dart';
import 'package:auto_ai_diagnistic/Auth%20Screens/sign_up_screen.dart';
import 'package:auto_ai_diagnistic/services/sign_in_service.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:auto_ai_diagnistic/bottom_navigation_screen.dart';
import '../session/session_manager.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isRememberMe = false;
  bool _isLoading = false;

  static const Color kOrange = Color(0xffFF7B00);
  static const Color kBlue = Color(0xff0EA5FF);
  static const Color kBg = Color(0xff01010D);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'A', color: Colors.white),
        ),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _handleSignIn() async {
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    debugPrint('🚀 [SignIn] Sign In button pressed');
    debugPrint('📧 Email: $email');

    if (email.isEmpty) {
      _showSnackBar('Please enter your email address.');
      return;
    }
    if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      _showSnackBar('Please enter a valid email address.');
      return;
    }
    if (password.isEmpty) {
      _showSnackBar('Please enter your password.');
      return;
    }
    if (password.length < 8) {
      _showSnackBar('Password must be at least 8 characters.');
      return;
    }

    setState(() => _isLoading = true);

    final result = await SignInService.login(
      email: email,
      password: password,
    );

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      debugPrint('🎉 [SignIn] Login successful!');

      try {
        final user = Map<String, dynamic>.from(result['user'] ?? {});
        final token = (result['token'] ?? '').toString().trim();

        debugPrint('🔑 [SignIn] Token to save: "${token.isEmpty ? "EMPTY ❌" : token}"');

        // ✅ Token explicitly set — spread se override nahi hoga
        await SessionManager.saveSession({
          'id': user['id'],
          'name': user['name'] ?? '',
          'email': user['email'] ?? '',
          'profile_picture': user['profile_picture'] ?? '',
          'token': token,
        });

        // ✅ Verify — session sahi save hua ya nahi
        await SessionManager.debugPrintAll();

        debugPrint('💾 [SignIn] Session saved! Token: "${token.isEmpty ? "EMPTY ❌" : "OK ✅"}"');
      } catch (e) {
        debugPrint('⚠️ [SignIn] Session save failed: $e');
      }

      _showSnackBar('Login successful!', isError: false);
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => BottomNavigationScreen()),
      );
    } else {
      debugPrint('❌ [SignIn] Login failed: ${result['message']}');
      _showSnackBar(result['message'] ?? 'Something went wrong.');
    }
  }

  Widget _gradientTextField({
    required TextEditingController controller,
    required String hint,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return CustomPaint(
      painter: const _LRGradientBorderPainter(),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontFamily: 'A',
        ),
        cursorColor: kOrange,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xff646464),
            fontSize: 12,
            fontFamily: 'A',
          ),
          suffixIcon: suffixIcon,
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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: screenHeight * 0.3,
                  width: screenWidth,
                  child: Image.asset(
                    "assets/images/signup&signIn.png",
                    fit: BoxFit.cover,
                  ),
                ),

                SizedBox(height: screenHeight * 0.02),

                Row(
                  children: const [
                    Text(
                      "Sign",
                      style: TextStyle(
                        color: Color(0xff0EA5FF),
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'A',
                      ),
                    ),
                    Text(
                      " In",
                      style: TextStyle(
                        color: Color(0xffFF7B00),
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'A',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Text(
                  "Welcome Back! Enter Your Account Details",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 13,
                    fontFamily: 'A',
                    fontWeight: FontWeight.w400,
                  ),
                ),

                const SizedBox(height: 24),

                _gradientTextField(
                  controller: _emailController,
                  hint: "Email Address...",
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 14),

                _gradientTextField(
                  controller: _passwordController,
                  hint: "Password...",
                  obscureText: !_isPasswordVisible,
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                            () => _isPasswordVisible = !_isPasswordVisible),
                    icon: _gradientEyeIcon(_isPasswordVisible),
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Transform.scale(
                          scale: 0.9,
                          child: Container(
                            height: 20,
                            width: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: _isRememberMe
                                  ? const LinearGradient(
                                colors: [
                                  Colors.blue,
                                  Color(0xffFF7B00),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                                  : null,
                            ),
                            child: Checkbox(
                              value: _isRememberMe,
                              onChanged: (value) {
                                setState(() {
                                  _isRememberMe = value ?? false;
                                });
                              },
                              shape: const CircleBorder(),
                              activeColor: Colors.transparent,
                              checkColor: Colors.white,
                              side: BorderSide(
                                color: _isRememberMe
                                    ? Colors.transparent
                                    : kOrange,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Remember Me",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 12,
                            fontFamily: 'A',
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ForgetPasswordScreen()),
                        );
                      },
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Colors.blue, Color(0xffFF7B00)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ).createShader(bounds),
                        child: const Text(
                          "Forget Password?",
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'A',
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0xffFF7B00),
                            decorationThickness: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                    image: AssetImage("assets/images/signInButton.png"),fit: BoxFit.contain,
                    )
                  ),
                  width: double.infinity,
                  height: 55,
                  child: CustomPaint(
                    painter: const _GradientBorderPainter(),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleSignIn,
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
                            "Sign In",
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

                SizedBox(height: screenHeight * 0.07),

                Center(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "Don't have an account? ",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 15,
                            fontFamily: 'A',
                          ),
                        ),
                        TextSpan(
                          text: "Sign Up",
                          style: TextStyle(
                            fontSize: 15,
                            fontFamily: 'A',
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: const Color(0xffFF7B00),
                            decorationThickness: 1.2,
                            color: const Color(0xffFF7B00)
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => SignUp()));
                            },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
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
    final paint = Paint();
    //   ..shader =  LinearGradient(
    //         colors: [Color(0xffFF7B00), Colors.blue],
    //         begin: Alignment.topCenter,
    //         end: Alignment.bottomCenter,
    //       )
    //     .createShader(rect)
    //   ..style = PaintingStyle.stroke
    //   ..strokeWidth = 1;
    // canvas.drawRRect(rRect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}