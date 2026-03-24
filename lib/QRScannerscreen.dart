import 'package:auto_ai_diagnistic/QRResultscreen.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  MobileScannerController? controller;

  bool isFlashOn = false;
  bool isScanned = false;
  bool cameraPermissionGranted = false;
  bool isLoading = true;

  late AnimationController animationController;
  late Animation<double> animation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    animation = Tween<double>(begin: 0, end: 1).animate(animationController);
    animationController.repeat();

    _requestCameraPermission();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _restartController();
    } else if (state == AppLifecycleState.paused) {
      controller?.stop();
    }
  }

  Future<void> _requestCameraPermission() async {
    setState(() {
      isLoading = true;
      isScanned = false;
    });

    final status = await Permission.camera.request();

    if (status.isGranted) {
      await _initController();
      setState(() {
        cameraPermissionGranted = true;
        isLoading = false;
      });
    } else {
      setState(() {
        cameraPermissionGranted = false;
        isLoading = false;
      });
    }
  }

  Future<void> _initController() async {
    await controller?.dispose();
    controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
    if (isFlashOn) {
      isFlashOn = false;
    }
  }

  Future<void> _restartController() async {
    if (!cameraPermissionGranted) return;
    try {
      await controller?.stop();
      await controller?.start();
      setState(() {
        isScanned = false;
        isFlashOn = false;
      });
    } catch (e) {
      await _initController();
      setState(() {
        isScanned = false;
        isFlashOn = false;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    animationController.dispose();
    controller?.dispose();
    super.dispose();
  }

  void _showResult(String code) {
    if (!mounted) return;
    controller?.stop();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRResultScreen(scannedCode: code),
      ),
    ).then((_) async {
      if (mounted) {
        setState(() => isScanned = false);
        await _restartController();
      }
    });
  }

  Widget _buildErrorWidget(
      BuildContext context, MobileScannerException error) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            Text(
              'Camera Error: ${error.errorCode.name}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                await _restartController();
                setState(() {});
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: isLoading
          ? const Center(
          child: CircularProgressIndicator(color: Colors.greenAccent))
          : !cameraPermissionGranted
          ? _buildPermissionDeniedUI()
          : _buildScannerUI(),
    );
  }

  Widget _buildPermissionDeniedUI() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.camera_alt_outlined,
                color: Colors.white54, size: 80),
            const SizedBox(height: 24),
            const Text(
              'Camera Permission Required',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Please allow camera access to scan QR codes.',
              style: TextStyle(color: Colors.white54, fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                await openAppSettings();
              },
              icon: const Icon(Icons.settings),
              label: const Text('Open Settings',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Go Back',
                  style: TextStyle(color: Colors.white54)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScannerUI() {
    return Stack(
      children: [
        /// CAMERA VIEW
        MobileScanner(
          controller: controller!,
          errorBuilder: _buildErrorWidget,
          onDetect: (barcodeCapture) {
            if (!isScanned) {
              final String? code =
                  barcodeCapture.barcodes.first.rawValue;
              if (code != null) {
                setState(() => isScanned = true);
                _showResult(code);
              }
            }
          },
        ),

        /// DARK OVERLAY
        CustomPaint(
          size: Size(
            MediaQuery.of(context).size.width,
            MediaQuery.of(context).size.height,
          ),
          painter: _OverlayPainter(),
        ),

        /// SCAN FRAME
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white38, width: 1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Stack(
                children: [
                  AnimatedBuilder(
                    animation: animationController,
                    builder: (context, child) {
                      return Positioned(
                        top: animation.value * 220,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 3,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.greenAccent,
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),

        /// CORNER ACCENTS
        Center(
          child: SizedBox(
            width: 250,
            height: 250,
            child: CustomPaint(painter: _CornerPainter()),
          ),
        ),

        /// TOP BAR
        Positioned(
          top: 50,
          left: 20,
          right: 20,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  height: 48,
                  width: 48,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Color(0xff088BDC40),
                        Color(0xffFF7B0040),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(1.5),
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black,
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 22,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const Text(
                'QR Scanner',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
              GestureDetector(
                onTap: () async {
                  await controller?.toggleTorch();
                  setState(() => isFlashOn = !isFlashOn);
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isFlashOn ? Colors.amber : Colors.black54,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isFlashOn ? Icons.flash_on : Icons.flash_off,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),

        /// BOTTOM TEXT
        const Positioned(
          bottom: 80,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              "Align QR code within the frame",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}

class _OverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withAlpha(140);
    const double boxSize = 250;
    final double left = (size.width - boxSize) / 2;
    final double top = (size.height - boxSize) / 2;
    final Rect scanRect = Rect.fromLTWH(left, top, boxSize, boxSize);
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(
          RRect.fromRectAndRadius(scanRect, const Radius.circular(20)));
    path.fillType = PathFillType.evenOdd;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const double len = 30.0;
    const double r = 20.0;

    canvas.drawLine(const Offset(r, 0), const Offset(r + len, 0), paint);
    canvas.drawLine(const Offset(0, r), const Offset(0, r + len), paint);
    canvas.drawLine(
        Offset(size.width - r, 0), Offset(size.width - r - len, 0), paint);
    canvas.drawLine(
        Offset(size.width, r), Offset(size.width, r + len), paint);
    canvas.drawLine(
        Offset(r, size.height), Offset(r + len, size.height), paint);
    canvas.drawLine(
        Offset(0, size.height - r), Offset(0, size.height - r - len), paint);
    canvas.drawLine(Offset(size.width - r, size.height),
        Offset(size.width - r - len, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height - r),
        Offset(size.width, size.height - r - len), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}