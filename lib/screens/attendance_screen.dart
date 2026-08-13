import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/app_theme.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  int _totalClasses   = 40;
  int _attendedClasses = 32;
  late AnimationController _arcController;
  late Animation<double> _arcAnimation;
  double _prevPct = 0;

  @override
  void initState() {
    super.initState();
    _arcController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _arcAnimation = Tween<double>(begin: 0, end: _percentage / 100)
        .animate(CurvedAnimation(parent: _arcController, curve: Curves.easeOutCubic));
    _arcController.forward();
  }

  @override
  void dispose() {
    _arcController.dispose();
    super.dispose();
  }

  double get _percentage =>
      _totalClasses > 0 ? (_attendedClasses / _totalClasses) * 100 : 0.0;

  void _animateTo(double newPct) {
    _arcAnimation = Tween<double>(begin: _prevPct / 100, end: newPct / 100)
        .animate(CurvedAnimation(parent: _arcController, curve: Curves.easeOutCubic));
    _arcController
      ..reset()
      ..forward();
    _prevPct = newPct;
  }

  Color get _riskColor {
    final p = _percentage;
    if (p >= 85) return AppColors.success;
    if (p >= 75) return const Color(0xFF10B981);
    if (p >= 65) return AppColors.warning;
    return AppColors.error;
  }

  String get _riskLabel {
    final p = _percentage;
    if (p >= 85) return 'Excellent';
    if (p >= 75) return 'Safe';
    if (p >= 65) return 'Warning';
    if (p >= 60) return 'Danger';
    return 'Critical';
  }

  String get _advice {
    final p = _percentage;
    if (p >= 75) {
      final canMiss = ((_attendedClasses - 0.75 * _totalClasses) / 0.75).floor();
      return canMiss > 0
          ? 'You can miss up to $canMiss more class(es) and stay above 75%.'
          : 'You are right at the boundary — attend every class from here.';
    } else {
      final toAttend = ((0.75 * _totalClasses - _attendedClasses) / 0.25).ceil();
      return 'Attend the next $toAttend consecutive classes without absence to reach 75%.';
    }
  }

  IconData get _riskIcon {
    if (_percentage >= 75) return Icons.check_circle_rounded;
    if (_percentage >= 65) return Icons.info_rounded;
    return Icons.warning_amber_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0914) : const Color(0xFFF5F3FF),
      appBar: _buildAppBar(isDark),
      body: Stack(
        children: [
          // Background orbs
          Positioned(top: -60, right: -60,
            child: Container(width: 200, height: 200,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: _riskColor.withValues(alpha: 0.06)))),
          Positioned(bottom: 100, left: -80,
            child: Container(width: 240, height: 240,
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.05)))),

          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            child: Column(
              children: [
                // Arc card
                _buildArcCard(isDark).animate().fade(duration: 500.ms).slideY(begin: 0.1, end: 0),
                const SizedBox(height: 20),
                // Stats row
                _buildStatsRow(isDark).animate().fade(delay: 150.ms, duration: 500.ms),
                const SizedBox(height: 20),
                // Sliders
                _buildSliderCard(isDark).animate().fade(delay: 250.ms, duration: 500.ms),
                const SizedBox(height: 20),
                // Advice
                _buildAdviceCard(isDark).animate().fade(delay: 350.ms, duration: 500.ms),
                const SizedBox(height: 20),
                // Tier reference
                _buildTierCard(isDark).animate().fade(delay: 450.ms, duration: 500.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Text('Attendance Analyzer',
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : AppColors.textPrimary,
        )),
      centerTitle: true,
      iconTheme: IconThemeData(color: isDark ? Colors.white : AppColors.textPrimary),
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(color: Colors.transparent),
        ),
      ),
    );
  }

  Widget _buildArcCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1A1830), const Color(0xFF12102A)]
              : [Colors.white, const Color(0xFFFAF9FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2B55) : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: _riskColor.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            width: 180,
            height: 180,
            child: AnimatedBuilder(
              animation: _arcAnimation,
              builder: (_, __) {
                return CustomPaint(
                  painter: _ArcPainter(
                    progress: _arcAnimation.value,
                    progressColor: _riskColor,
                    bgColor: isDark ? const Color(0xFF1E1B3A) : Colors.grey.shade100,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: _percentage),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (_, val, __) => Text(
                            '${val.toStringAsFixed(1)}%',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text('Attendance',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          )),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _riskColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _riskColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_riskIcon, color: _riskColor, size: 16),
                const SizedBox(width: 6),
                Text(_riskLabel,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: _riskColor,
                  )),
              ],
            ),
          ),
          if (_percentage >= 85)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text('🎉 Keep up the great work!',
                style: GoogleFonts.inter(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: AppColors.success))
              .animate().fade(duration: 400.ms).scale(begin: const Offset(0.8, 0.8), end: const Offset(1.0, 1.0), curve: Curves.easeOutBack),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isDark) {
    return Row(
      children: [
        Expanded(child: _StatCard('Attended', '$_attendedClasses', Icons.check_circle_outline_rounded, AppColors.success, isDark)),
        const SizedBox(width: 12),
        Expanded(child: _StatCard('Total', '$_totalClasses', Icons.calendar_today_outlined, AppColors.primary, isDark)),
        const SizedBox(width: 12),
        Expanded(child: _StatCard('Missed', '${_totalClasses - _attendedClasses}', Icons.cancel_outlined, AppColors.error, isDark)),
      ],
    );
  }

  Widget _buildSliderCard(bool isDark) {
    return _GlassCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ADJUST CLASSES',
            style: GoogleFonts.inter(
              fontSize: 10, fontWeight: FontWeight.w800,
              letterSpacing: 1.2, color: AppColors.primary)),
          const SizedBox(height: 16),
          _buildSliderRow('Attended Classes', _attendedClasses, 0, _totalClasses.toDouble(), AppColors.success, isDark,
            (val) => setState(() {
              _attendedClasses = val.toInt();
              _animateTo(_percentage);
            })),
          const SizedBox(height: 8),
          Divider(color: isDark ? const Color(0xFF2D2B55) : Colors.grey.shade200),
          const SizedBox(height: 8),
          _buildSliderRow('Total Classes', _totalClasses, 1, 120, AppColors.primary, isDark,
            (val) => setState(() {
              _totalClasses = val.toInt();
              if (_attendedClasses > _totalClasses) _attendedClasses = _totalClasses;
              _animateTo(_percentage);
            })),
        ],
      ),
    );
  }

  Widget _buildSliderRow(String label, int value, double min, double max,
      Color color, bool isDark, ValueChanged<double> onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.inter(
              fontWeight: FontWeight.w600, fontSize: 13.5,
              color: isDark ? Colors.white : AppColors.textPrimary)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('$value', style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800, fontSize: 15, color: color)),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            inactiveTrackColor: color.withValues(alpha: 0.15),
            thumbColor: color,
            overlayColor: color.withValues(alpha: 0.12),
            trackHeight: 4,
          ),
          child: Slider(
            value: value.toDouble(),
            min: min, max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildAdviceCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _riskColor.withValues(alpha: 0.12),
            _riskColor.withValues(alpha: 0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _riskColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _riskColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_riskIcon, color: _riskColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recommendation',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14, fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.textPrimary)),
                const SizedBox(height: 6),
                Text(_advice,
                  style: GoogleFonts.inter(
                    fontSize: 13, height: 1.5,
                    color: isDark ? Colors.grey.shade300 : AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTierCard(bool isDark) {
    final tiers = [
      ('≥ 85%', 'Excellent — can miss some classes', AppColors.success),
      ('75–84%', 'Safe — stay regular', const Color(0xFF10B981)),
      ('65–74%', 'Warning — approach HOD', AppColors.warning),
      ('60–64%', 'Danger — apply condonation', AppColors.error),
      ('< 60%', 'Critical — cannot write exam', const Color(0xFF991B1B)),
    ];
    return _GlassCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ATTENDANCE TIERS',
            style: GoogleFonts.inter(
              fontSize: 10, fontWeight: FontWeight.w800,
              letterSpacing: 1.2, color: AppColors.primary)),
          const SizedBox(height: 14),
          ...tiers.map((t) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(width: 10, height: 10,
                  decoration: BoxDecoration(color: t.$3, shape: BoxShape.circle)),
                const SizedBox(width: 10),
                SizedBox(width: 72,
                  child: Text(t.$1, style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700, fontSize: 12.5, color: t.$3))),
                Expanded(child: Text(t.$2, style: GoogleFonts.inter(
                  fontSize: 12.5,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600))),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

// ── Stat Card ────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  final bool isDark;
  const _StatCard(this.label, this.value, this.icon, this.color, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1830) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.08), blurRadius: 12)],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800, fontSize: 20, color: color)),
          Text(label, style: GoogleFonts.inter(
            fontSize: 10.5, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
        ],
      ),
    );
  }
}

// ── Glass Card ────────────────────────────────────────────────
class _GlassCard extends StatelessWidget {
  final Widget child;
  final bool isDark;
  const _GlassCard({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1830) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2B55) : Colors.grey.shade200),
      ),
      child: child,
    );
  }
}

// ── Custom Arc Painter ───────────────────────────────────────
class _ArcPainter extends CustomPainter {
  final double progress;
  final Color progressColor, bgColor;
  const _ArcPainter({required this.progress, required this.progressColor, required this.bgColor});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 14.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - strokeWidth / 2;
    const startAngle = pi * 0.7;
    const sweepTotal = pi * 1.6;

    final bgPaint = Paint()
      ..color = bgColor
      ..style  = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
        startAngle, sweepTotal, false, bgPaint);

    if (progress > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final gradient = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepTotal * progress,
        colors: [progressColor.withValues(alpha: 0.7), progressColor],
      );
      final progressPaint = Paint()
        ..shader = gradient.createShader(rect)
        ..style  = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, sweepTotal * progress, false, progressPaint);
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.progressColor != progressColor;
}