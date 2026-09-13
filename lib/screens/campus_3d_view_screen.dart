import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../themes/app_theme.dart';
import '../navigation/data/campus_data.dart';
import '../navigation/models/campus_location.dart';
import '../navigation/widgets/campus_map.dart';
import '../navigation/utils/schematic_turns.dart';

class Campus3DViewScreen extends StatefulWidget {
  final CampusLocation fromLocation;
  final CampusLocation toLocation;
  final List<int> routeIds;
  final double distanceMeters;

  const Campus3DViewScreen({
    super.key,
    required this.fromLocation,
    required this.toLocation,
    required this.routeIds,
    required this.distanceMeters,
  });

  @override
  State<Campus3DViewScreen> createState() => _Campus3DViewScreenState();
}

class _Campus3DViewScreenState extends State<Campus3DViewScreen> {
  late final List<NavStep> _steps;
  int _stepIndex = 0;

  @override
  void initState() {
    super.initState();
    _steps = SchematicTurns.generate(widget.routeIds);
  }

  void _next() {
    if (_stepIndex < _steps.length - 1) {
      setState(() => _stepIndex++);
    } else {
      Navigator.maybePop(context);
    }
  }

  void _prev() {
    if (_stepIndex > 0) setState(() => _stepIndex--);
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (widget.distanceMeters / 80).ceil();
    final isLastStep = _steps.isEmpty || _stepIndex == _steps.length - 1;
    final currentStep = _steps.isNotEmpty ? _steps[_stepIndex].instruction : 'Calculating route...';

    return Scaffold(
      backgroundColor: const Color(0xFF0B0B14),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppColors.primaryGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 18, offset: const Offset(0, 6)),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step ${_stepIndex + 1} of ${_steps.isEmpty ? 1 : _steps.length}',
                          style: GoogleFonts.inter(fontSize: 11, color: Colors.white.withValues(alpha: 0.8), fontWeight: FontWeight.w600),
                        ),
                        Text(
                          currentStep,
                          style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${widget.distanceMeters.round()} m', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                      Text('$minutes min', style: GoogleFonts.inter(fontSize: 11, color: Colors.white.withValues(alpha: 0.75))),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    color: const Color(0xFF14141F),
                    child: Center(
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0016)
                          ..rotateX(1.02)
                          ..scale(1.6),
                        child: SizedBox(
                          width: double.infinity,
                          height: double.infinity,
                          child: CampusMap(
                            locations: campusLocations,
                            onLocationTap: (_) {},
                            routeIds: widget.routeIds,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _stepIndex > 0 ? _prev : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        isLastStep ? 'Finish' : 'Next Step',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
