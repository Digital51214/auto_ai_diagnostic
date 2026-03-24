import 'dart:math';
import 'package:auto_ai_diagnistic/Auth%20Screens/sign_up_screen.dart';
import 'package:flutter/material.dart';
import 'onboarding_page_one.dart';
import 'onboarding_page_two.dart';

class MainOnboardingScreen extends StatefulWidget {
  const MainOnboardingScreen({super.key});

  @override
  State<MainOnboardingScreen> createState() => _MainOnboardingScreenState();
}

class _MainOnboardingScreenState extends State<MainOnboardingScreen>
    with SingleTickerProviderStateMixin {

  final PageController _pageController = PageController();
  int _tapCount = 0;

  late AnimationController _animationController;
  late Animation<double> _animation;

  double _currentProgress = 0.333; // Start 33.3%

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _animation = Tween<double>(begin: 0.333, end: 0.333)
        .animate(_animationController)
      ..addListener(() {
        setState(() {
          _currentProgress = _animation.value;
        });
      });
  }

  void _animateProgress(double from, double to, {VoidCallback? onComplete}) {
    _animation = Tween<double>(begin: from, end: to).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    )..addListener(() {
      setState(() {
        _currentProgress = _animation.value;
      });
    });

    _animationController.forward(from: 0).then((_) {
      if (onComplete != null) onComplete();
    });
  }

  void _nextPage() {
    if (_tapCount == 0) {
      // 1st tap: 33.3% → 66.6%, page 2 open
      _animateProgress(_currentProgress, 0.666, onComplete: () {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
        setState(() {
          _currentProgress = 0.666;
        });
      });
      _tapCount = 1;

    } else if (_tapCount == 1) {
      // 2nd tap: 66.6% → 100%, then navigate
      _animateProgress(_currentProgress, 1.0, onComplete: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => SignUp()),
        );
      });
      _tapCount = 2;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final screenHeight = mq.size.height;
    final screenWidth = mq.size.width;
    final bottomPadding = mq.padding.bottom;

    final double progressSize = screenWidth * 0.175;
    final double innerButtonSize = progressSize * 0.9;
    final double iconSize = progressSize * 0.42;
    final double bottomPosition = screenHeight * 0.04 + bottomPadding;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ✅ Horizontal scroll enabled with BouncingScrollPhysics
          PageView(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (index) {
              // Sync progress bar and _tapCount when user swipes manually
              double newProgress = index == 0 ? 0.333 : 0.666;
              _animateProgress(_currentProgress, newProgress);
              setState(() {
                _tapCount = index;
              });
            },
            children: const [
              OnboardingPageOne(),
              OnboardingPageTwo(),
            ],
          ),

          Positioned(
            bottom: bottomPosition,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: _nextPage,
                child: SizedBox(
                  height: progressSize,
                  width: progressSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [

                      // Outer border circle
                      Container(
                        height: progressSize,
                        width: progressSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white12, width: 2),
                        ),
                      ),

                      // Progress arc
                      CustomPaint(
                        size: Size(progressSize, progressSize),
                        painter: GradientProgressPainter(_currentProgress),
                      ),

                      // Gradient border + black inner + icon
                      Container(
                        height: innerButtonSize,
                        width: innerButtonSize,
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Color(0xffFF0057),
                              Color(0xffFCF40E),
                              Color(0xffFF7B00),
                              Color(0xff6284FF),
                            ],
                          ),
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black,
                          ),
                          child: Center(
                            child: Image(
                              image: const AssetImage("assets/images/Vector.png"),
                              height: iconSize,
                              width: iconSize,
                            ),
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GradientProgressPainter extends CustomPainter {
  final double progress;

  GradientProgressPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFF7B00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final double sweepAngle = 2 * pi * progress;

    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      -pi / 2,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant GradientProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}