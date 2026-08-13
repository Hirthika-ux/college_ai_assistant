import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../themes/app_theme.dart';
import '../main.dart';
import '../services/chat_service.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0914) : const Color(0xFFF5F3FF),
      body: CustomScrollView(
        slivers: [
          // Gradient header
          SliverAppBar(
            expandedHeight: 160,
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
                    Positioned(top: -30, right: -30,
                      child: Container(width: 140, height: 140,
                        decoration: BoxDecoration(shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.07)))),
                    Positioned(bottom: -20, left: 40,
                      child: Container(width: 100, height: 100,
                        decoration: BoxDecoration(shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.05)))),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 70, 24, 20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.settings_rounded,
                                color: Colors.white, size: 28),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Settings',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                )),
                              Text('Customize your experience',
                                style: GoogleFonts.inter(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 13,
                                )),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(height: 1,
                    color: Colors.white.withValues(alpha: 0.1)),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Appearance
                const _SectionLabel('Appearance'),
                const SizedBox(height: 10),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    ValueListenableBuilder<ThemeMode>(
                      valueListenable: MyApp.themeNotifier,
                      builder: (_, mode, __) => _SettingsTile(
                        icon: mode == ThemeMode.dark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        iconColor: mode == ThemeMode.dark
                            ? const Color(0xFF818CF8)
                            : const Color(0xFFF59E0B),
                        title: 'Dark Mode',
                        subtitle: 'Toggle between light and dark theme',
                        isDark: isDark,
                        trailing: Switch.adaptive(
                          value: mode == ThemeMode.dark,
                          activeTrackColor: AppColors.primary,
                          activeThumbColor: Colors.white,
                          onChanged: (val) => MyApp.themeNotifier.value =
                              val ? ThemeMode.dark : ThemeMode.light,
                        ),
                      ),
                    ),
                  ],
                ).animate().fade(delay: 100.ms).slideY(begin: 0.1, end: 0),

                const SizedBox(height: 24),

                // Voice & Speech
                const _SectionLabel('Voice & Speech'),
                const SizedBox(height: 10),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    ValueListenableBuilder<double>(
                      valueListenable: SettingsService.instance.speechRate,
                      builder: (_, rate, __) => _SettingsTile(
                        icon: Icons.speed_rounded,
                        iconColor: const Color(0xFF06B6D4),
                        title: 'Speech Speed',
                        subtitle: 'Adjust text-to-speech reading speed',
                        isDark: isDark,
                        trailing: null,
                        bottom: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                          child: Row(
                            children: [
                              Text('Slow', style: GoogleFonts.inter(
                                fontSize: 11,
                                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                              Expanded(
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    activeTrackColor: AppColors.primary,
                                    inactiveTrackColor: AppColors.primary.withValues(alpha: 0.15),
                                    thumbColor: AppColors.primary,
                                    trackHeight: 3,
                                  ),
                                  child: Slider(
                                    value: rate,
                                    min: 0.1, max: 1.0,
                                    onChanged: (v) =>
                                        SettingsService.instance.speechRate.value = v,
                                  ),
                                ),
                              ),
                              Text('Fast', style: GoogleFonts.inter(
                                fontSize: 11,
                                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Divider(height: 1,
                      color: isDark ? const Color(0xFF2D2B55) : Colors.grey.shade200),
                    ValueListenableBuilder<bool>(
                      valueListenable: SettingsService.instance.soundEffects,
                      builder: (_, enabled, __) => _SettingsTile(
                        icon: Icons.spatial_audio_rounded,
                        iconColor: const Color(0xFF8B5CF6),
                        title: 'Sound Effects',
                        subtitle: 'Play sounds on mic status change',
                        isDark: isDark,
                        trailing: Switch.adaptive(
                          value: enabled,
                          activeTrackColor: AppColors.primary,
                          activeThumbColor: Colors.white,
                          onChanged: (v) =>
                              SettingsService.instance.soundEffects.value = v,
                        ),
                      ),
                    ),
                  ],
                ).animate().fade(delay: 200.ms).slideY(begin: 0.1, end: 0),

                const SizedBox(height: 24),

                // Data Management
                const _SectionLabel('Data Management'),
                const SizedBox(height: 10),
                _SettingsCard(
                  isDark: isDark,
                  children: [
                    _SettingsTile(
                      icon: Icons.delete_sweep_rounded,
                      iconColor: AppColors.error,
                      title: 'Clear Chat History',
                      subtitle: 'Delete all offline chat sessions permanently',
                      isDark: isDark,
                      trailing: null,
                      onTap: () => _showClearDialog(context, isDark),
                    ),
                  ],
                ).animate().fade(delay: 300.ms).slideY(begin: 0.1, end: 0),

                const SizedBox(height: 40),

                // App version
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Campus AI v1.0.0 · Offline Mode',
                          style: GoogleFonts.inter(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            color: AppColors.primary)),
                      ),
                      const SizedBox(height: 8),
                      Text('Made for students, by students ❤️',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: isDark ? Colors.grey.shade600 : Colors.grey.shade500)),
                    ],
                  ),
                ).animate().fade(delay: 400.ms),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1830) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Clear All Chats?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
        content: Text('This will delete all offline message histories and cannot be undone.',
          style: GoogleFonts.inter()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.inter(
              color: isDark ? Colors.grey.shade300 : AppColors.textPrimary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error, foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              ChatService.instance.clearAllSessions();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All chat sessions cleared.')));
            },
            child: Text('Clear All', style: GoogleFonts.inter())),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(text.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 10.5, fontWeight: FontWeight.w800,
          letterSpacing: 1.2, color: AppColors.primary)),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;
  const _SettingsCard({required this.children, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1830) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0xFF2D2B55) : Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(children: children),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title, subtitle;
  final bool isDark;
  final Widget? trailing;
  final Widget? bottom;
  final VoidCallback? onTap;
  const _SettingsTile({
    required this.icon, required this.iconColor,
    required this.title, required this.subtitle,
    required this.isDark, required this.trailing,
    this.bottom, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600, fontSize: 14,
                        color: onTap != null && iconColor == AppColors.error
                            ? AppColors.error
                            : (isDark ? Colors.white : AppColors.textPrimary))),
                      Text(subtitle, style: GoogleFonts.inter(
                        fontSize: 12, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
                if (onTap != null && trailing == null)
                  Icon(Icons.chevron_right_rounded,
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade400),
              ],
            ),
            if (bottom != null) bottom!,
          ],
        ),
      ),
    );
  }
}