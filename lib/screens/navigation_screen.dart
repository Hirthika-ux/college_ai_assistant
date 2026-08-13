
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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<_LocationItem> _locations = const [
    _LocationItem('A Block', 'CSE & IT', Icons.computer_rounded, Color(0xFF6366F1)),
    _LocationItem('B Block', 'ECE & EEE', Icons.electrical_services_rounded, Color(0xFF8B5CF6)),
    _LocationItem('C Block', 'Mech & Civil', Icons.precision_manufacturing_rounded, Color(0xFF06B6D4)),
    _LocationItem('Library', '8 AM – 6 PM', Icons.auto_stories_rounded, Color(0xFF10B981)),
    _LocationItem('Canteen', '8 AM – 5 PM', Icons.restaurant_rounded, Color(0xFFF59E0B)),
    _LocationItem('Admin Block', 'Offices & Cell', Icons.account_balance_rounded, Color(0xFFEF4444)),
  ];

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
    _searchController.dispose();
    _pulseController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final results = _locations.where((loc) {
      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return true;
      return loc.title.toLowerCase().contains(q) ||
          loc.subtitle.toLowerCase().contains(q);
    }).toList();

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

            const SizedBox(height: 20),

            // Search Bar
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A1830) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF2D2B55) : Colors.grey.shade200,
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Search campus locations...',
                  hintStyle: GoogleFonts.inter(
                    fontSize: 14,
                    color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                  ),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade500),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                ),
              ),
            ).animate().fade(delay: 350.ms),

            const SizedBox(height: 20),

            // Location blocks grid
            Align(
              alignment: Alignment.centerLeft,
              child: Text('CAMPUS LOCATIONS',
                style: GoogleFonts.inter(
                  fontSize: 10.5, fontWeight: FontWeight.w800,
                  letterSpacing: 1.2, color: AppColors.primary)),
            ).animate().fade(delay: 400.ms),
            const SizedBox(height: 12),

            _buildSearchResults(isDark, results),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults(bool isDark, List<_LocationItem> results) {
    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.location_off_rounded, size: 40, color: AppColors.primary.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 16),
            Text('No locations found',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700, fontSize: 15,
                color: isDark ? Colors.white : AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text('Try a different search term or category',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade500)),
            const SizedBox(height: 20),
          ],
        ),
      ).animate().fade(duration: 300.ms);
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: results.asMap().entries.map((e) =>
        _LocationCard(e.value.title, e.value.subtitle, e.value.icon, e.value.color, isDark)
          .animate().fade(delay: Duration(milliseconds: 500 + e.key * 80))
          .slideY(begin: 0.1, end: 0)
      ).toList(),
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
    final dotPaint = Paint()..color = color.withValues(alpha: color.a * 1.5);
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}

class _LocationItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _LocationItem(this.title, this.subtitle, this.icon, this.color);
}