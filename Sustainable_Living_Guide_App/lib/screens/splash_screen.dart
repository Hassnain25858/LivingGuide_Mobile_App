// splash_screen.dart

import 'package:ecoliving/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import 'dart:html' as html;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  late AnimationController _pulseController;
  late AnimationController _leafController;
  late AnimationController _barController;
  late AnimationController _dotsController;

  late Animation<double> _pulseAnim;
  late Animation<double> _leafAnim;
  late Animation<double> _barAnim;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _leafController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _leafAnim = Tween<double>(begin: -0.1, end: 0.1).animate(
      CurvedAnimation(parent: _leafController, curve: Curves.easeInOut),
    );

    _barController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();

    _barAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _barController, curve: Curves.easeOut),
    );

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // ── KEY FIX: Sirf '/' pe aaye hain toh redirect karo ──
    // Agar /carbon ya /challenges jaise URL pe refresh hua
    // toh splash redirect nahi karega
    final currentPath = html.window.location.pathname ?? '/';
    final isRootPath = currentPath == '/' || currentPath.isEmpty;

    if (isRootPath) {
     Future.delayed(const Duration(milliseconds: 3500), () async {
  if (!mounted) return;
  final currentPath = html.window.location.pathname ?? '/';
  if (currentPath != '/' && currentPath.isNotEmpty) return; // sirf '/' pe redirect
  final loggedIn = await ApiService.isLoggedIn();
  if (!mounted) return;
  Navigator.pushReplacementNamed(context, loggedIn ? '/home' : '/auth');
});
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _leafController.dispose();
    _barController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.splashGradient,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [

            Positioned(
              top: -180, left: -170,
              child: _blob(500, opacity: 0.04),
            ),
            Positioned(
              bottom: -110, right: -90,
              child: _blob(320, opacity: 0.06),
            ),

            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                ScaleTransition(
                  scale: _pulseAnim,
                  child: Container(
                    width: 112, height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: RotationTransition(
                        turns: _leafAnim,
                        child: const Text(
                          '🌿',
                          style: TextStyle(fontSize: 50),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                Text(
                  'EcoLiving',
                  style: GoogleFonts.poppins(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -1,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'SUSTAINABLE LIVING GUIDE',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.6),
                    letterSpacing: 2.5,
                  ),
                ),
              ],
            ),

            Positioned(
              bottom: 88,
              child: Container(
                width: 170, height: 3,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: AnimatedBuilder(
                  animation: _barAnim,
                  builder: (_, __) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _barAnim.value,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.5),
                            Colors.white,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: 64,
              child: Row(
                children: List.generate(3, (i) => _dot(i)),
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _blob(double size, {double opacity = 0.05}) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }

  Widget _dot(int index) {
    return AnimatedBuilder(
      animation: _dotsController,
      builder: (_, __) {
        final offset = ((_dotsController.value - index * 0.2) % 1.0);
        final scale = offset < 0.5
            ? 1.0 + offset
            : 2.0 - offset;
        final opacity = offset < 0.5 ? 0.25 + offset * 1.5 : 1.0;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3.5),
          child: Transform.scale(
            scale: scale.clamp(1.0, 1.5),
            child: Container(
              width: 7, height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(opacity.clamp(0.25, 1.0)),
              ),
            ),
          ),
        );
      },
    );
  }
}