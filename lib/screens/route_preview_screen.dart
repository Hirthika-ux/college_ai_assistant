import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'campus_3d_view_screen.dart';

import '../themes/app_theme.dart';
import '../navigation/data/campus_data.dart';
import '../navigation/models/campus_location.dart';
import '../navigation/widgets/campus_map.dart';

class RoutePreviewScreen extends StatelessWidget {
  final CampusLocation fromLocation;
  final CampusLocation toLocation;
  final List<int> routeIds;
  final double distanceMeters;

  const RoutePreviewScreen({
    super.key,
    required this.fromLocation,
    required this.toLocation,
    required this.routeIds,
    required this.distanceMeters,
  });

  @override
  Widget build(BuildContext context) {
    final minutes = (distanceMeters / 80).ceil(); // rough walking speed estimate

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textPrimary),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Route Preview',
          style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE4E4EC)),
                  ),
                  child: CampusMap(
                    locations: campusLocations,
                    onLocationTap: (_) {},
                    routeIds: routeIds,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${fromLocation.name} → ${toLocation.name}',
                      style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
              child: Row(
                children: [
                  Icon(Icons.timer_outlined, size: 15, color: Colors.grey.shade600),
                  const SizedBox(width: 5),
                  Text('$minutes min', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade700)),
                  const SizedBox(width: 14),
                  Icon(Icons.place_outlined, size: 15, color: Colors.grey.shade600),
                  const SizedBox(width: 5),
                  Text('${distanceMeters.round()} m', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade700)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Campus3DViewScreen(
                          fromLocation: fromLocation,
                          toLocation: toLocation,
                          routeIds: routeIds,
                          distanceMeters: distanceMeters,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'Start Navigation',
                    style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w700),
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