import 'package:auto_ai_diagnistic/Auth%20Screens/privacy_screen.dart';
import 'package:auto_ai_diagnistic/Auth%20Screens/sign_in_screen.dart';
import 'package:auto_ai_diagnistic/Auth%20Screens/terms_conditions_screen.dart';
import 'package:auto_ai_diagnistic/services/sign_up_service.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isChecked = false;
  bool _isLoading = false;

  static const Color kOrange = Color(0xffFF7B00);

  static const Color kBg = Color(0xff01010D);

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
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

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'A', color: Colors.white),
        ),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _handleSignup() async {
    FocusScope.of(context).unfocus();

    final name = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    debugPrint('🚀 [SignUp] Sign Up button pressed');
    debugPrint('👤 Username: $name');
    debugPrint('📧 Email: $email');

    // ── Validations ──────────────────────────────────
    if (name.isEmpty) {
      debugPrint('⚠️ [SignUp] Validation failed: Name is empty');
      _showSnackBar('Please enter your username.');
      return;
    }
    if (email.isEmpty) {
      debugPrint('⚠️ [SignUp] Validation failed: Email is empty');
      _showSnackBar('Please enter your email address.');
      return;
    }
    if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      debugPrint('⚠️ [SignUp] Validation failed: Invalid email format');
      _showSnackBar('Please enter a valid email address.');
      return;
    }
    if (password.isEmpty) {
      debugPrint('⚠️ [SignUp] Validation failed: Password is empty');
      _showSnackBar('Please enter a password.');
      return;
    }
    if (password.length < 8) {
      debugPrint('⚠️ [SignUp] Validation failed: Password too short');
      _showSnackBar('Password must be at least 8 characters.');
      return;
    }
    if (password != confirmPassword) {
      debugPrint('⚠️ [SignUp] Validation failed: Passwords do not match');
      _showSnackBar('Passwords do not match.');
      return;
    }
    if (!_isChecked) {
      debugPrint('⚠️ [SignUp] Validation failed: Terms not accepted');
      _showSnackBar('Please accept Terms & Conditions and Privacy Policy.');
      return;
    }

    // ── API Call ──────────────────────────────────────
    setState(() => _isLoading = true);
    debugPrint('⏳ [SignUp] Calling SignUpService.register...');

    final result = await SignUpService.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: confirmPassword,
    );

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      debugPrint('🎉 [SignUp] Registration successful! User: ${result['user']}');

      _showSnackBar('Account created successfully!', isError: false);

      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => SignIn()),
      );
    } else {
      debugPrint('❌ [SignUp] Registration failed: ${result['message']}');
      _showSnackBar(result['message'] ?? 'Something went wrong.');
    }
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

                // Top image/logo
                SizedBox(
                  height: screenHeight * 0.3,
                  width: screenWidth,
                  child: Image.asset(
                    "assets/images/signup&signIn.png",
                    fit: BoxFit.cover,
                  ),
                ),

                SizedBox(height: screenHeight * 0.02),

                // Title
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
                      " Up",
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

                // Username
                _gradientTextField(
                  controller: _usernameController,
                  hint: "Username...",
                ),

                const SizedBox(height: 14),

                // Email
                _gradientTextField(
                  controller: _emailController,
                  hint: "Email Address...",
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 14),

                // Password
                _gradientTextField(
                  controller: _passwordController,
                  hint: "Password...",
                  obscureText: !_isPasswordVisible,
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _isPasswordVisible = !_isPasswordVisible),
                    icon: _gradientEyeIcon(_isPasswordVisible),
                  ),
                ),

                const SizedBox(height: 14),

                // Confirm Password
                _gradientTextField(
                  controller: _confirmPasswordController,
                  hint: "Confirm Password...",
                  obscureText: !_isConfirmPasswordVisible,
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                            () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
                    icon: _gradientEyeIcon(_isConfirmPasswordVisible),
                  ),
                ),

                const SizedBox(height: 18),

                // Terms & Conditions Row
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
                          gradient: _isChecked
                              ? const LinearGradient(
                            colors: [Colors.blue, Color(0xffFF7B00)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                              : null,
                        ),
                        child: Checkbox(
                          value: _isChecked,
                          onChanged: (value) {
                            setState(() {
                              _isChecked = value ?? false;
                            });
                          },
                          shape: const CircleBorder(),
                          activeColor: Colors.transparent,
                          checkColor: Colors.white,
                          side: BorderSide(
                            color: _isChecked ? Colors.transparent : kOrange,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: "I agree with all ",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 11,
                                fontFamily: 'A',
                              ),
                            ),
                            TextSpan(
                              text: "Terms & Conditions",
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                fontSize: 11,
                                decorationColor: kOrange,
                                fontFamily: 'A',
                                fontWeight: FontWeight.w500,
                                foreground: Paint()
                                  ..shader = const LinearGradient(
                                    colors: [Colors.blue, Color(0xffFF7B00)],
                                  ).createShader(
                                      const Rect.fromLTWH(0, 0, 500, 70)),
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => TermsConditions()));
                                },
                            ),
                            TextSpan(
                              text: " and ",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 11,
                                fontFamily: 'A',
                              ),
                            ),
                            TextSpan(
                              text: "Privacy Policy",
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                decorationColor: kOrange,
                                color: kOrange,
                                fontSize: 11,
                                fontFamily: 'A',
                                fontWeight: FontWeight.w500,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => PrivacyPolicy()));
                                },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // Sign Up Button
                Container(
                  decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("assets/images/signInButton.png"),fit: BoxFit.contain,
                      )
                  ),
                  width: double.infinity,
                  height: 52,
                  child: CustomPaint(
                    painter: const _GradientBorderPainter(),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleSignup,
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
                            "Sign Up",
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

                SizedBox(height: screenHeight * 0.055),

                // Already have an account
                Center(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "Already have an account? ",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 15,
                            fontFamily: 'A',
                          ),
                        ),
                        TextSpan(
                          text: "Sign In",
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                            decorationColor: kOrange,
                            fontSize: 15,
                            fontFamily: 'A',
                            fontWeight: FontWeight.w600,
                            color: Color(0xffFF7B00)
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => SignIn()));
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

// Left → Right gradient border painter for TextFields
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