// lib/screens/navigation_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:latlong2/latlong.dart';

import '../themes/app_theme.dart';
import '../navigation/data/campus_data.dart';
import '../navigation/models/campus_location.dart';
import '../navigation/utils/campus_router.dart';
import 'route_preview_screen.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  CampusLocation? _fromLocation;
  CampusLocation? _toLocation;

  List<int>? _routeIds;

  bool _isFindingRoute = false;
  double? _routeDistanceMeters;

  @override
  void initState() {
    super.initState();

    // Default locations
    _fromLocation = _findLocation(12); // Canteen
    _toLocation = _findLocation(13); // TK Block / Library / COE
  }

  // ------------------------------------------------------------
  // FIND LOCATION BY ID
  // ------------------------------------------------------------

  CampusLocation? _findLocation(int id) {
    try {
      return campusLocations.firstWhere(
        (location) => location.id == id,
      );
    } catch (_) {
      return null;
    }
  }

  // ------------------------------------------------------------
  // FIND ROUTE
  // ------------------------------------------------------------

  Future<void> _findRoute() async {
    if (_fromLocation == null || _toLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select both From and To locations.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isFindingRoute = true;
      _routeIds = null;
      _routeDistanceMeters = null;
    });

    try {
      // Convert campus locations to LatLng
      final start = LatLng(
        _fromLocation!.lat,
        _fromLocation!.lng,
      );

      final end = LatLng(
        _toLocation!.lat,
        _toLocation!.lng,
      );

      // Build route IDs for drawing the route on campus map
      final routeIds = CampusRouter.buildRouteIds(
        start,
        end,
      );

      // Build actual LatLng route
      final route = CampusRouter.buildRoute(
        start,
        end,
      );

      if (!mounted) return;

      setState(() {
        _routeIds = routeIds;

        _routeDistanceMeters = route != null
            ? CampusRouter.routeDistanceMeters(route)
            : null;

        _isFindingRoute = false;
      });

      // Navigate to Route Preview once we have a route + distance
      if (routeIds != null && _routeDistanceMeters != null && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RoutePreviewScreen(
              fromLocation: _fromLocation!,
              toLocation: _toLocation!,
              routeIds: routeIds,
              distanceMeters: _routeDistanceMeters!,
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isFindingRoute = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to find route.',
          ),
        ),
      );
    }
  }

  // ------------------------------------------------------------
  // SELECT FROM LOCATION
  // ------------------------------------------------------------

  void _selectFromLocation() {
    _showLocationPicker(
      title: 'Select starting point',
      selected: _fromLocation,
      onSelected: (location) {
        setState(() {
          _fromLocation = location;
          _routeIds = null;
          _routeDistanceMeters = null;
        });
      },
    );
  }

  // ------------------------------------------------------------
  // SELECT TO LOCATION
  // ------------------------------------------------------------

  void _selectToLocation() {
    _showLocationPicker(
      title: 'Select destination',
      selected: _toLocation,
      onSelected: (location) {
        setState(() {
          _toLocation = location;
          _routeIds = null;
          _routeDistanceMeters = null;
        });
      },
    );
  }

  // ------------------------------------------------------------
  // LOCATION PICKER
  // ------------------------------------------------------------

  void _showLocationPicker({
    required String title,
    required CampusLocation? selected,
    required ValueChanged<CampusLocation> onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.72,
            child: Column(
              children: [
                const SizedBox(height: 12),

                // Drag handle
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 18),

                // Title
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Location list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                    itemCount: campusLocations.length,
                    itemBuilder: (context, index) {
                      final location = campusLocations[index];

                      final isSelected =
                          selected?.id == location.id;

                      return ListTile(
                        onTap: () {
                          onSelected(location);
                          Navigator.pop(context);
                        },

                        // Icon
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: location.type.color
                                .withValues(alpha: 0.12),
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                          child: Icon(
                            location.type.icon,
                            color: location.type.color,
                            size: 20,
                          ),
                        ),

                        // Location name
                        title: Text(
                          location.name,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        // Location ID
                        subtitle: Text(
                          'Location ${location.id}',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),

                        // Selected indicator
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                              )
                            : const Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.grey,
                              ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------
  // LOCATION FIELD
  // ------------------------------------------------------------

  Widget _locationField({
    required String label,
    required CampusLocation? location,
    required VoidCallback onTap,
    required bool fromField,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade600,
          ),
        ),

        const SizedBox(height: 7),

        // Field
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            height: 52,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: const Color(0xFFE4E4EC),
              ),
            ),
            child: Row(
              children: [
                // Location icon
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.primary
                        .withValues(alpha: 0.09),
                    borderRadius:
                        BorderRadius.circular(9),
                  ),
                  child: Icon(
                    fromField
                        ? Icons.location_on_rounded
                        : Icons.place_rounded,
                    size: 17,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(width: 10),

                // Location name
                Expanded(
                  child: Text(
                    location?.name ?? 'Select location',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),

                // Dropdown icon
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.grey.shade500,
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // POPULAR DESTINATION
  // ------------------------------------------------------------

  Widget _popularDestination(
    CampusLocation? location,
  ) {
    if (location == null) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _toLocation = location;
          _routeIds = null;
          _routeDistanceMeters = null;
        });
      },
      child: Container(
        height: 43,
        margin: const EdgeInsets.only(bottom: 2),
        child: Row(
          children: [
            // Icon circle
            Container(
              width: 29,
              height: 29,
              decoration: BoxDecoration(
                color: location.type.color
                    .withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                location.type.icon,
                size: 15,
                color: location.type.color,
              ),
            ),

            const SizedBox(width: 10),

            // Name
            Expanded(
              child: Text(
                location.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            // Arrow
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // BUILD SCREEN
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FC),

      // --------------------------------------------------------
      // APP BAR
      // --------------------------------------------------------

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7FC),
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: AppColors.textPrimary,
          ),
          onPressed: () {
            Navigator.maybePop(context);
          },
        ),

        title: Text(
          'Campus Navigation',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),

        centerTitle: false,
      ),

      // IMPORTANT:
      // No bottom navigation is added here.
      // Your existing app-level Chat / Attendance /
      // Map / Settings navigation remains outside this screen.

      // --------------------------------------------------------
      // BODY
      // --------------------------------------------------------

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            18,
            2,
            18,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ------------------------------------------------
              // FROM
              // ------------------------------------------------

              _locationField(
                label: 'From',
                location: _fromLocation,
                onTap: _selectFromLocation,
                fromField: true,
              ).animate().fade(
                    duration: 250.ms,
                  ),

              const SizedBox(height: 18),

              // ------------------------------------------------
              // TO
              // ------------------------------------------------

              _locationField(
                label: 'To',
                location: _toLocation,
                onTap: _selectToLocation,
                fromField: false,
              ).animate().fade(
                    delay: 70.ms,
                    duration: 250.ms,
                  ),

              const SizedBox(height: 18),

              // ------------------------------------------------
              // FIND ROUTE BUTTON
              // ------------------------------------------------

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _isFindingRoute
                      ? null
                      : _findRoute,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(11),
                    ),
                  ),
                  child: _isFindingRoute
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Find Route',
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ).animate().fade(
                    delay: 120.ms,
                    duration: 250.ms,
                  ),

              // ------------------------------------------------
              // ROUTE RESULT
              // ------------------------------------------------

              if (_routeDistanceMeters != null) ...[
                const SizedBox(height: 13),

                Container(
                  width: double.infinity,
                  height: 43,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary
                        .withValues(alpha: 0.07),
                    borderRadius:
                        BorderRadius.circular(11),
                    border: Border.all(
                      color: AppColors.primary
                          .withValues(alpha: 0.15),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.directions_walk_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),

                      const SizedBox(width: 8),

                      Text(
                        '${_routeDistanceMeters!.round()} m walking',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const Spacer(),

                      Text(
                        '${_routeIds?.length ?? 0} points',
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 27),

              // ------------------------------------------------
              // POPULAR DESTINATIONS
              // ------------------------------------------------

              Text(
                'Popular Destinations',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 9),

              // TK Block / Library / COE
              _popularDestination(
                _findLocation(13),
              ),

              // Canteen
              _popularDestination(
                _findLocation(12),
              ),

              // CS Block
              _popularDestination(
                _findLocation(14),
              ),

              // Tennis Court
              _popularDestination(
                _findLocation(19),
              ),

              // Basketball Court
              _popularDestination(
                _findLocation(20),
              ),

              // Boys Hostel
              _popularDestination(
                _findLocation(22),
              ),

              // Girls Hostel
              _popularDestination(
                _findLocation(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}