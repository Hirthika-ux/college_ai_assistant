import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../themes/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'onboarding_screen.dart';
import 'main_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _orbController;

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    Timer(const Duration(milliseconds: 3400), () async {
      if (!mounted) return;
      final prefs = await SharedPreferences.getInstance();
      final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;
      debugPrint('DEBUG READ: hasSeenOnboarding = $hasSeenOnboarding');
        if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) =>
              hasSeenOnboarding ? const MainShell() : const OnboardingScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    });
  }

  @override
  void dispose() {
    _orbController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size   = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF0A0914), const Color(0xFF0F0E1A), const Color(0xFF14122B)]
                : [const Color(0xFFF0EEFF), const Color(0xFFE8E4FF), const Color(0xFFF5F3FF)],
          ),
        ),
        child: Stack(
          children: [
            // Animated orbs
            AnimatedBuilder(
              animation: _orbController,
              builder: (_, __) {
                final t = _orbController.value;
                return Stack(
                  children: [
                    Positioned(
                      top: size.height * 0.08 + sin(t * 2 * pi) * 18,
                      left: size.width * 0.1 + cos(t * 2 * pi) * 12,
                      child: _Orb(size: 220,
                        color: const Color(0xFF6366F1).withValues(alpha: isDark ? 0.18 : 0.12)),
                    ),
                    Positioned(
                      top: size.height * 0.55 + cos(t * 2 * pi) * 14,
                      right: size.width * 0.05 + sin(t * 2 * pi) * 10,
                      child: _Orb(size: 180,
                        color: const Color(0xFF8B5CF6).withValues(alpha: isDark ? 0.15 : 0.10)),
                    ),
                    Positioned(
                      bottom: size.height * 0.1 + sin(t * 2 * pi + 1) * 16,
                      left: size.width * 0.2 + cos(t * 2 * pi + 1) * 8,
                      child: _Orb(size: 150,
                        color: const Color(0xFF06B6D4).withValues(alpha: isDark ? 0.12 : 0.08)),
                    ),
                  ],
                );
              },
            ),

            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: AppColors.primaryGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 40,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.smart_toy_rounded,
                        color: Colors.white, size: 56),
                  )
                      .animate()
                      .scale(duration: 700.ms, curve: Curves.easeOutBack)
                      .shimmer(delay: 900.ms, duration: 1200.ms),

                  const SizedBox(height: 36),

                  // Title
                  ShaderMask(
                    shaderCallback: (b) => const LinearGradient(
                      colors: [Color(0xFF818CF8), Color(0xFF4F46E5)],
                    ).createShader(b),
                    child: Text(
                      'Campus AI',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -1,
                      ),
                    ),
                  )
                      .animate()
                      .fade(delay: 300.ms, duration: 600.ms)
                      .slideY(begin: 0.2, end: 0, delay: 300.ms, duration: 600.ms),

                  const SizedBox(height: 8),

                  Text(
                    'Your Intelligent College Assistant',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      letterSpacing: 0.2,
                    ),
                  )
                      .animate()
                      .fade(delay: 600.ms, duration: 600.ms),

                  const SizedBox(height: 60),

                  // Feature pills
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      _FeaturePill('📋 Regulations', isDark),
                      _FeaturePill('📊 Attendance', isDark),
                      _FeaturePill('🗺️ Navigation', isDark),
                      _FeaturePill('💼 Placements', isDark),
                    ],
                  )
                      .animate()
                      .fade(delay: 900.ms, duration: 600.ms)
                      .slideY(begin: 0.15, end: 0, delay: 900.ms),

                  const SizedBox(height: 56),

                  // Loading bar
                  Container(
                    width: 60,
                    height: 3,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.06),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: const LinearProgressIndicator(
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                  ).animate().fade(delay: 1200.ms),
                ],
              ),
            ),

            // Bottom tag
            Positioned(
              bottom: 28,
              left: 0,
              right: 0,
              child: Text(
                'English & Tamil · Offline Ready',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                  color: isDark
                      ? Colors.grey.shade600
                      : Colors.grey.shade500,
                ),
              ).animate().fade(delay: 1600.ms),
            ),
          ],
        ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  final double size;
  final Color color;
  const _Orb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final String label;
  final bool isDark;
  const _FeaturePill(this.label, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : AppColors.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.grey.shade300 : AppColors.textPrimary,
        ),
      ),
    );
  }
}