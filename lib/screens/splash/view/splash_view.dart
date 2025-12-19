import 'dart:async';
import 'dart:math';

import 'package:cio_instructions/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


const Color kNeonPurple = Color(0xff913a81);
const Color kDeepPurple = Color(0xFF483D8B);
const Color kLightPurpleBg = Color(0xFFF3F3FB);

const kPrimaryGradient = LinearGradient(
  begin: Alignment.bottomRight,
  end: Alignment.topLeft,
  colors: [
    kDeepPurple,
    kNeonPurple,       // Main neon purple

      // Deep purple
  ],
);

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<NeonDot> _dots = [];
  final int _numberOfDots = 20;

  @override
  void initState() {
    super.initState();

    // Configure status bar
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    // Animation for the floating dots
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    // Generate dots
    for (int i = 0; i < _numberOfDots; i++) {
      _dots.add(NeonDot());
    }

    // Navigate after 3 seconds
    Timer(const Duration(seconds: 3), () {
      Navigator.pushNamedAndRemoveUntil(context, Routes.dashboardScreen, (route) => false,);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Stack(
          children: [
            // 1. Main Gradient Background
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: kPrimaryGradient,
              ),
            ),

          // 2. Texture Circles (Matching your Dashboard Header)
          // Top Right Large Circle
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Middle Left Circle
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            left: -50,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Bottom Right Circle
          Positioned(
            bottom: -50,
            right: -20,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // 3. Animated Particles (Neon Dots)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: NeonDotsPainter(_dots),
                  size: Size.infinite,
                );
              },
            ),
          ),

          // 4. Central Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Container with Glow
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          spreadRadius: 5,
                        )
                      ]
                  ),
                  child: Icon(Icons.play_circle_fill_outlined, color: Colors.white.withOpacity(0.8), size: 90)
                ),
                const SizedBox(height: 30),
                const Text(
                  "CIO INSTRUCTIONS",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Your response is valuable for us.",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          // 5. Loader at the bottom
          Positioned(
            bottom: 90,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withOpacity(0.9)),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

// --- Animation Classes ---

class NeonDot {
  late double x;
  late double y;
  late double radius;
  late double speed;
  late double opacity;

  NeonDot() {
    reset();
  }

  void reset() {
    final random = Random();
    x = random.nextDouble();
    y = random.nextDouble();
    radius = random.nextDouble() * 3 + 1; // Small delicate dots
    speed = random.nextDouble() * 0.003 + 0.001;
    opacity = random.nextDouble() * 0.4 + 0.1; // Subtle opacity
  }
}

class NeonDotsPainter extends CustomPainter {
  final List<NeonDot> dots;

  NeonDotsPainter(this.dots);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (var dot in dots) {
      dot.y -= dot.speed; // Float upwards

      // Reset if off screen
      if (dot.y < 0) {
        dot.y = 1.0;
        dot.x = Random().nextDouble();
      }

      paint.color = Colors.white.withOpacity(dot.opacity);
      canvas.drawCircle(
        Offset(dot.x * size.width, dot.y * size.height),
        dot.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}