
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/app_theme.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});
  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _rotateController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 1600))..repeat(reverse: true);
    _rotateController = AnimationController(vsync: this,
        duration: const Duration(seconds: 20))..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0914) : const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Campus Navigation',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : AppColors.textPrimary)),
        centerTitle: true,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : AppColors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          children: [
            // Map placeholder with animated grid
            _buildMapPlaceholder(isDark)
                .animate().fade(duration: 500.ms).scale(begin: const Offset(0.95, 0.95)),

            const SizedBox(height: 24),

            // Status chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (_, __) => Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(
                            alpha: 0.4 + _pulseController.value * 0.6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('Waiting for Campus 3D Model Assets',
                    style: GoogleFonts.inter(
                      fontSize: 12.5, fontWeight: FontWeight.w600,
                      color: AppColors.primary)),
                ],
              ),
            ).animate().fade(delay: 300.ms),

            const SizedBox(height: 24),

            // Location blocks grid
            Text('CAMPUS LOCATIONS',
              style: GoogleFonts.inter(
                fontSize: 10.5, fontWeight: FontWeight.w800,
                letterSpacing: 1.2, color: AppColors.primary))
                .animate().fade(delay: 400.ms),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _LocationCard('A Block', 'CSE & IT', Icons.computer_rounded, const Color(0xFF6366F1), isDark),
                _LocationCard('B Block', 'ECE & EEE', Icons.electrical_services_rounded, const Color(0xFF8B5CF6), isDark),
                _LocationCard('C Block', 'Mech & Civil', Icons.precision_manufacturing_rounded, const Color(0xFF06B6D4), isDark),
                _LocationCard('Library', '8 AM – 6 PM', Icons.auto_stories_rounded, const Color(0xFF10B981), isDark),
                _LocationCard('Canteen', '8 AM – 5 PM', Icons.restaurant_rounded, const Color(0xFFF59E0B), isDark),
                _LocationCard('Admin Block', 'Offices & Cell', Icons.account_balance_rounded, const Color(0xFFEF4444), isDark),
              ].asMap().entries.map((e) =>
                e.value.animate().fade(delay: Duration(milliseconds: 500 + e.key * 80))
                    .slideY(begin: 0.1, end: 0)
              ).toList(),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPlaceholder(bool isDark) {
    return Container(
      height: 260,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1A1830), const Color(0xFF0F0E1A)]
              : [const Color(0xFFEEF2FF), const Color(0xFFE0E7FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2B55) : Colors.indigo.shade100),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Rotating grid
            AnimatedBuilder(
              animation: _rotateController,
              builder: (_, __) => CustomPaint(
                size: const Size(double.infinity, 260),
                painter: _GridPainter(
                  color: AppColors.primary.withValues(alpha: isDark ? 0.08 : 0.06),
                ),
              ),
            ),
            // Orbs
            Positioned(top: 20, left: 30,
              child: Container(width: 80, height: 80,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.08)))),
            Positioned(bottom: 20, right: 40,
              child: Container(width: 60, height: 60,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.07)))),
            // Center pin
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (_, child) {
                      final scale = 1.0 + _pulseController.value * 0.08;
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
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
                            blurRadius: 24, spreadRadius: 2),
                        ],
                      ),
                      child: const Icon(Icons.map_rounded,
                          color: Colors.white, size: 36),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('3D Campus Map',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18, fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text('Interactive navigation coming soon',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final bool isDark;
  const _LocationCard(this.title, this.subtitle, this.icon, this.color, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1830) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.08), blurRadius: 12)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700, fontSize: 13,
                  color: isDark ? Colors.white : AppColors.textPrimary)),
                Text(subtitle, style: GoogleFonts.inter(
                  fontSize: 11,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color color;
  const _GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = 1;
    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    // Diagonal dots at intersections
    final dotPaint = Paint()..color = color.withValues(alpha: color.opacity * 1.5);
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}