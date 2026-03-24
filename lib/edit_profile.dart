import 'dart:io';
import 'package:auto_ai_diagnistic/services/profile_edit_service.dart';
import 'package:auto_ai_diagnistic/session/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final usernameController = TextEditingController();

  File? _pickedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  String _avatarInitial = 'U';
  String _profilePictureUrl = '';
  String _savedImagePath = '';

  static const Color kOrange = Color(0xffFF7B00);
  static const Color kBlue = Color(0xff0EA5FF);
  static const Color kBg = Color(0xff01010D);

  @override
  void initState() {
    super.initState();
    _loadSessionData();
  }

  Future<void> _loadSessionData() async {
    final userData = await SessionManager.getUserData();
    final savedPath = await SessionManager.getProfileImagePath();
    if (userData != null) {
      setState(() {
        usernameController.text = userData['name'] ?? '';
        _profilePictureUrl = userData['profile_picture'] ?? '';
        final name = userData['name'] ?? '';
        _avatarInitial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
        _savedImagePath = savedPath;
      });
    }
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);

    final result = await ProfileService.updateProfile(
      name: usernameController.text.trim(),
      profileImage: _pickedImage,  // ← yeh base64 ban jayega agar photo pick kiya
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      _showSnackBar(result['message'] ?? 'Profile updated!', isError: false);
      Navigator.pop(context, true);
    } else {
      _showSnackBar(result['message'] ?? 'Something went wrong.', isError: true);
    }
  }

  void _showSnackBar(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'A')),
        backgroundColor: isError ? Colors.redAccent : kOrange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (file != null) {
      setState(() {
        _pickedImage = File(file.path);
        _savedImagePath = file.path;
      });
      await SessionManager.saveProfileImagePath(file.path);
    }
  }

  void _showImageSourceSheet(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xff0D0D1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.symmetric(horizontal: w * 0.06, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: const [
                Text(
                  "Choose ",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'A',
                    color: kBlue,
                  ),
                ),
                Text(
                  "Image",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'A',
                    color: kOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _sourceOption(
              icon: Icons.camera_alt_outlined,
              label: "Take a Photo",
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            const SizedBox(height: 12),
            _sourceOption(
              icon: Icons.photo_library_outlined,
              label: "Choose from Gallery",
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _sourceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: const _LRGradientBorderPainter(),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            color: Colors.transparent,
          ),
          child: Row(
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.blue, kOrange],
                ).createShader(bounds),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 16),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'A',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(double w) {
    Widget avatarChild;

    if (_pickedImage != null) {
      avatarChild = Image.file(
        _pickedImage!,
        width: w * 0.26,
        height: w * 0.26,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _defaultAvatar(w),
      );
    } else if (_savedImagePath.isNotEmpty) {
      avatarChild = Image.file(
        File(_savedImagePath),
        width: w * 0.26,
        height: w * 0.26,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _defaultAvatar(w),
      );
    } else if (_profilePictureUrl.isNotEmpty) {
      avatarChild = Image.network(
        _profilePictureUrl,
        width: w * 0.26,
        height: w * 0.26,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _defaultAvatar(w),
      );
    } else {
      avatarChild = _defaultAvatar(w);
    }

    return avatarChild;
  }

  Widget _defaultAvatar(double w) {
    return Container(
      width: w * 0.26,
      height: w * 0.26,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue, kOrange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          _avatarInitial,
          style: TextStyle(
            color: Colors.white,
            fontSize: w * 0.10,
            fontFamily: 'A',
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: kBg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: Column(
                        children: [
                          SizedBox(height: h * 0.015),

                          // ── Header ──────────────────────────────
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Image.asset(
                                    'assets/images/privacy.png',
                                    height: 50,
                                    width: 50,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                const Spacer(),
                                Row(
                                  children: const [
                                    Text(
                                      "Edit ",
                                      style: TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'A',
                                        color: kBlue,
                                      ),
                                    ),
                                    Text(
                                      "Profile",
                                      style: TextStyle(
                                        fontSize: 25,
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

                          SizedBox(height: h * 0.05),

                          // ── Avatar ───────────────────────────────
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              CustomPaint(
                                painter: _CircleGradientBorderPainter(),
                                child: Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: ClipOval(
                                    child: _buildAvatar(w),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _showImageSourceSheet(context),
                                child: Container(
                                  width: w * 0.08,
                                  height: w * 0.08,
                                  margin: const EdgeInsets.only(right: 4, bottom: 4),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [Colors.blue, kOrange],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: h * 0.045),

                          // ── Fields ───────────────────────────────
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: _GradientTextField(
                              controller: usernameController,
                              hint: "Name...",
                            ),
                          ),

                          SizedBox(height: h * 0.04),

                          // ── Update Button ────────────────────────
                          SizedBox(
                            height: h * 0.065,
                            width: w * 0.9,
                            child: CustomPaint(
                              painter: const _GradientBorderPainter(),
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _updateProfile,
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
                                      "Update",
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

                          const Spacer(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Gradient TextField Widget ────────────────────────────────────────────────
class _GradientTextField extends StatelessWidget {
  const _GradientTextField({
    required this.controller,
    required this.hint,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _LRGradientBorderPainter(),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(
          fontSize: 13,
          fontFamily: 'A',
          color: Colors.white,
        ),
        cursorColor: Color(0xffFF7B00),
        decoration: const InputDecoration(
          hintStyle: TextStyle(
            fontSize: 13,
            fontFamily: 'A',
            color: Color(0xff646464),
          ),
          filled: true,
          fillColor: Colors.transparent,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(30)),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(30)),
            borderSide: BorderSide.none,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(30)),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

// ── Painters ─────────────────────────────────────────────────────────────────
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
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius - 1, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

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