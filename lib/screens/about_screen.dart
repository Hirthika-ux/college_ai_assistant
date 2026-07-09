import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0914) : const Color(0xFFF5F3FF),
      body: CustomScrollView(
        slivers: [
          // Hero header
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: Colors.transparent,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: AppColors.primaryGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(top: -40, right: -40,
                      child: Container(width: 160, height: 160,
                        decoration: BoxDecoration(shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.07)))),
                    Positioned(bottom: -30, left: 20,
                      child: Container(width: 120, height: 120,
                        decoration: BoxDecoration(shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.05)))),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.smart_toy_rounded,
                                color: Colors.white, size: 44),
                          ),
                          const SizedBox(height: 12),
                          Text('Campus AI',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white, fontSize: 24,
                              fontWeight: FontWeight.w800)),
                          Text('Version 1.0.0 · Beta',
                            style: GoogleFonts.inter(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Tagline
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1A1830) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark ? const Color(0xFF2D2B55) : Colors.grey.shade200),
                  ),
                  child: Text(
                    'A premium bilingual AI assistant built specifically for college students — covering regulations, attendance, placements, campus navigation, and more. Fully offline-capable, with a Kotlin backend ready to connect.',
                    style: GoogleFonts.inter(
                      fontSize: 14, height: 1.6,
                      color: isDark ? Colors.grey.shade300 : AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ).animate().fade(delay: 100.ms),

                const SizedBox(height: 24),

                // Features
                _SectionLabel('KEY FEATURES', isDark),
                const SizedBox(height: 12),
                ..._features.asMap().entries.map((e) =>
                  _FeatureCard(e.value, isDark)
                      .animate()
                      .fade(delay: Duration(milliseconds: 200 + e.key * 80))
                      .slideX(begin: -0.05, end: 0)
                ),

                const SizedBox(height: 24),

                // Tech stack
                _SectionLabel('TECH STACK', isDark),
                const SizedBox(height: 12),
                _TechCard(isDark).animate().fade(delay: 600.ms),

                const SizedBox(height: 32),

                // Credits
                Center(
                  child: Column(
                    children: [
                      Text('Designed & Developed with ❤️',
                        style: GoogleFonts.inter(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                      const SizedBox(height: 4),
                      Text('Empowering students, one query at a time',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: isDark ? Colors.grey.shade600 : Colors.grey.shade500)),
                    ],
                  ),
                ).animate().fade(delay: 700.ms),
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  static const _features = [
    (Icons.forum_rounded, 'AI Chat Assistant', 'Bilingual Q&A for college rules, fees, courses — English & Tamil', Color(0xFF6366F1)),
    (Icons.mic_rounded, 'Voice Navigation', 'Speak your question — offline speech recognition in both languages', Color(0xFF8B5CF6)),
    (Icons.analytics_rounded, 'Attendance Analyzer', 'Real-time attendance risk calculation with actionable advice', Color(0xFF10B981)),
    (Icons.map_rounded, '3D Campus Navigation', 'Interactive campus map with block, lab & facility locations', Color(0xFF06B6D4)),
    (Icons.account_balance_rounded, 'Department Info', 'Contacts, HODs, facilities for all departments', Color(0xFFF59E0B)),
    (Icons.description_rounded, 'Regulation Explainer', 'R2021 & R2017 regulations explained in plain language', Color(0xFFEF4444)),
    (Icons.school_rounded, 'Course & Certificate Guide', 'Step-by-step procedures for all official documents', Color(0xFF3B82F6)),
  ];
}

class _FeatureCard extends StatelessWidget {
  final (IconData, String, String, Color) feature;
  final bool isDark;
  const _FeatureCard(this.feature, this.isDark);

  @override
  Widget build(BuildContext context) {
    final (icon, title, subtitle, color) = feature;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1830) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.06), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700, fontSize: 14,
                  color: isDark ? Colors.white : AppColors.textPrimary)),
                const SizedBox(height: 3),
                Text(subtitle, style: GoogleFonts.inter(
                  fontSize: 12, height: 1.4,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TechCard extends StatelessWidget {
  final bool isDark;
  const _TechCard(this.isDark);

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Flutter / Dart', 'Frontend framework', const Color(0xFF06B6D4)),
      ('Kotlin', 'Backend (by collaborator)', const Color(0xFF8B5CF6)),
      ('Google Fonts', 'Typography — Inter & Plus Jakarta Sans', const Color(0xFF6366F1)),
      ('Flutter TTS / STT', 'Voice I/O — bilingual', const Color(0xFF10B981)),
      ('Material 3', 'Design system', const Color(0xFFF59E0B)),
    ];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1830) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? const Color(0xFF2D2B55) : Colors.grey.shade200),
      ),
      child: Column(
        children: items.map((item) {
          final (tech, desc, color) = item;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(width: 8, height: 8,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 12),
                Text(tech, style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700, fontSize: 13,
                  color: isDark ? Colors.white : AppColors.textPrimary)),
                const SizedBox(width: 8),
                Expanded(child: Text(desc, style: GoogleFonts.inter(
                  fontSize: 12,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                  overflow: TextOverflow.ellipsis)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final bool isDark;
  const _SectionLabel(this.text, this.isDark);
  @override
  Widget build(BuildContext context) {
    return Text(text, style: GoogleFonts.inter(
      fontSize: 10.5, fontWeight: FontWeight.w800,
      letterSpacing: 1.2, color: AppColors.primary));
  }
}