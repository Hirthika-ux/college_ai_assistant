import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/campus_location.dart';
import '../data/campus_data.dart';
import '../data/campus_paths.dart';
import '../data/campus_layout.dart';

enum _FeatureKind { water, court, landmark, building }

_FeatureKind _kindOf(int id) {
  switch (id) {
    case 21:
      return _FeatureKind.water;
    case 19:
    case 20:
      return _FeatureKind.court;
    case 28:
      return _FeatureKind.landmark;
    default:
      return _FeatureKind.building;
  }
}

class CampusMap extends StatelessWidget {
  final List<CampusLocation> locations;
  final CampusLocation? selected;
  final ValueChanged<CampusLocation> onLocationTap;
  final List<int>? routeIds;
  final LatLng? currentLocation;

  const CampusMap({
    super.key,
    required this.locations,
    required this.onLocationTap,
    this.selected,
    this.routeIds,
    this.currentLocation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.green.shade50, const Color(0xFFE3EEDD)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final sx = w / kLayoutCanvasW;
          final sy = h / kLayoutCanvasH;

          Offset projectLayout(int id) {
            final box = campusLayout[id];
            if (box == null) return Offset(w / 2, h / 2);
            return Offset(box.center.dx * sx, box.center.dy * sy);
          }

          Size scaledSize(int id) {
            final box = campusLayout[id] ?? const LayoutBox(0, 0, 60, 60);
            return Size(box.w * sx, box.h * sy);
          }

          Offset? projectGeo(LatLng point) {
            if (campusLocations.isEmpty) return null;
            final minLat = campusLocations.map((l) => l.lat).reduce((a, b) => a < b ? a : b);
            final maxLat = campusLocations.map((l) => l.lat).reduce((a, b) => a > b ? a : b);
            final minLng = campusLocations.map((l) => l.lng).reduce((a, b) => a < b ? a : b);
            final maxLng = campusLocations.map((l) => l.lng).reduce((a, b) => a > b ? a : b);
            if (maxLat == minLat || maxLng == minLng) return null;
            final nx = (point.longitude - minLng) / (maxLng - minLng);
            final ny = 1 - (point.latitude - minLat) / (maxLat - minLat);
            return Offset(w * nx, h * ny);
          }

          final locById = {for (final l in campusLocations) l.id: l};

          return Stack(
            children: [
              ...[26, 18].where((id) => campusLayout.containsKey(id)).map((id) {
                final box = campusLayout[id]!;
                return Positioned(
                  left: box.x * sx,
                  top: box.y * sy,
                  child: _LawnPatch(
                    width: box.w * sx,
                    height: box.h * sy,
                    seed: id,
                  ),
                );
              }),

              CustomPaint(
                size: Size(w, h),
                painter: _RoadPainter(
                  edges: campusPathEdges,
                  locById: locById,
                  projectLayout: projectLayout,
                  routeIds: routeIds,
                ),
              ),

              if (currentLocation != null)
                Builder(builder: (_) {
                  final p = projectGeo(currentLocation!);
                  if (p == null) return const SizedBox.shrink();
                  return Positioned(
                    left: p.dx.clamp(0, w) - 11,
                    top: p.dy.clamp(0, h) - 11,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: const Color(0xFF06B6D4),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF06B6D4).withValues(alpha: 0.55),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  );
                }),

              if (locById.containsKey(18))
                Builder(builder: (_) {
                  final loc = locById[18]!;
                  final p = projectLayout(18);
                  final isSelected = loc.id == selected?.id;
                  return Positioned(
                    left: p.dx - 26,
                    top: p.dy - 12,
                    child: GestureDetector(
                      onTap: () => onLocationTap(loc),
                      child: _GardenLabel(id: loc.id, isSelected: isSelected),
                    ),
                  );
                }),

              ...locations.where((loc) => loc.id != 26 && loc.id != 18).map((loc) {
                final p = projectLayout(loc.id);
                final size = scaledSize(loc.id);
                final isSelected = loc.id == selected?.id;
                final kind = _kindOf(loc.id);

                Widget feature;
                switch (kind) {
                  case _FeatureKind.water:
                    feature = _WaterBlock(size: size, loc: loc, isSelected: isSelected);
                    break;
                  case _FeatureKind.court:
                    feature = _CourtBlock(size: size, loc: loc, isSelected: isSelected, isTennis: loc.id == 19);
                    break;
                  case _FeatureKind.landmark:
                    feature = _LandmarkMedallion(size: size, loc: loc, isSelected: isSelected);
                    break;
                  case _FeatureKind.building:
                    feature = _BuildingBlock(size: size, loc: loc, isSelected: isSelected);
                    break;
                }

                return Positioned(
                  left: (p.dx - size.width / 2).clamp(0, w - size.width),
                  top: (p.dy - size.height / 2).clamp(0, h - size.height),
                  child: GestureDetector(
                    onTap: () => onLocationTap(loc),
                    child: feature,
                  ),
                );
              }),

              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 6),
                    ],
                  ),
                  child: const Icon(Icons.explore_rounded, color: Color(0xFF4F46E5), size: 20),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LawnPatch extends StatelessWidget {
  final double width;
  final double height;
  final int seed;

  const _LawnPatch({
    required this.width,
    required this.height,
    required this.seed,
  });

  @override
  Widget build(BuildContext context) {
    if (width <= 0 || height <= 0) return const SizedBox.shrink();
    final rand = Random(seed);
    final treeCount = ((width * height) / 4200).clamp(4, 22).toInt();

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFDCEBD2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC3DCB4), width: 1.2),
      ),
      child: Stack(
        children: List.generate(treeCount, (i) {
          final dx = rand.nextDouble() * (width - 14);
          final dy = rand.nextDouble() * (height - 14);
          return Positioned(
            left: dx,
            top: dy,
            child: Icon(
              Icons.park_rounded,
              size: 12 + rand.nextDouble() * 6,
              color: Color.lerp(const Color(0xFF6FA05A), const Color(0xFF3F7D3F), rand.nextDouble()),
            ),
          );
        }),
      ),
    );
  }
}

class _GardenLabel extends StatelessWidget {
  final int id;
  final bool isSelected;
  const _GardenLabel({required this.id, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withValues(alpha: isSelected ? 1 : 0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: isSelected ? 2.5 : 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.park_rounded, color: Colors.white, size: 13),
          const SizedBox(width: 3),
          Text('$id', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _BuildingBlock extends StatelessWidget {
  final Size size;
  final CampusLocation loc;
  final bool isSelected;

  const _BuildingBlock({required this.size, required this.loc, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final baseColor = loc.type.color;
    final roofColor = Color.lerp(baseColor, Colors.black, 0.38)!;
    final wallTop = Color.lerp(baseColor, Colors.white, 0.18)!;
    final wallBottom = Color.lerp(baseColor, Colors.black, 0.10)!;

    final roofHeight = (size.height * 0.24).clamp(7.0, 20.0);
    final wallHeight = size.height - roofHeight;

    final cols = (wallHeight > 18 && size.width > 26) ? (size.width / 40).floor().clamp(1, 4) : 0;
    final rows = wallHeight > 26 ? (wallHeight / 22).floor().clamp(1, 2) : 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isSelected ? 0.32 : 0.20),
            blurRadius: isSelected ? 12 : 7,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: wallHeight,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [wallTop, wallBottom],
                  ),
                ),
              ),
            ),
            if (cols > 0 && rows > 0)
              Positioned(
                left: 4,
                right: 4,
                top: 4,
                height: (wallHeight - 8).clamp(10.0, wallHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(rows, (_) {
                    return Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(cols, (__) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: roofHeight,
              child: Container(color: roofColor),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.7),
                    width: isSelected ? 3 : 1.4,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 3,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.32),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(loc.type.icon, color: Colors.white, size: 13),
                        const SizedBox(width: 3),
                        Text('${loc.id}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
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

class _CourtBlock extends StatelessWidget {
  final Size size;
  final CampusLocation loc;
  final bool isSelected;
  final bool isTennis;

  const _CourtBlock({required this.size, required this.loc, required this.isSelected, required this.isTennis});

  @override
  Widget build(BuildContext context) {
    final baseColor = loc.type.color;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        color: Color.lerp(baseColor, Colors.black, 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white, width: isSelected ? 3 : 1.6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isSelected ? 0.3 : 0.18),
            blurRadius: isSelected ? 10 : 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          CustomPaint(size: size, painter: _CourtLinesPainter(isTennis: isTennis)),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(loc.type.icon, color: Colors.white, size: 13),
                    const SizedBox(width: 3),
                    Text('${loc.id}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CourtLinesPainter extends CustomPainter {
  final bool isTennis;
  _CourtLinesPainter({required this.isTennis});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    if (isTennis) {
      canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), paint);
      final centerPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..strokeWidth = 1.3
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), centerPaint);
    } else {
      final radius = (size.width < size.height ? size.width : size.height) * 0.18;
      canvas.drawCircle(Offset(size.width / 2, size.height / 2), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CourtLinesPainter oldDelegate) => false;
}

class _WaterBlock extends StatelessWidget {
  final Size size;
  final CampusLocation loc;
  final bool isSelected;

  const _WaterBlock({required this.size, required this.loc, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final radius = (size.width < size.height ? size.width : size.height) * 0.3;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7DD3E8), Color(0xFF2D9CBF)],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white, width: isSelected ? 3 : 1.6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isSelected ? 0.3 : 0.16),
            blurRadius: isSelected ? 10 : 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          CustomPaint(size: size, painter: _WaveLinesPainter()),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.water_rounded, color: Colors.white, size: 13),
                    const SizedBox(width: 3),
                    Text('${loc.id}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    for (int i = 1; i <= 2; i++) {
      final y = size.height * (i / 3);
      final path = ui.Path()..moveTo(0, y);
      path.quadraticBezierTo(size.width * 0.25, y - 3, size.width * 0.5, y);
      path.quadraticBezierTo(size.width * 0.75, y + 3, size.width, y);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WaveLinesPainter oldDelegate) => false;
}

class _LandmarkMedallion extends StatelessWidget {
  final Size size;
  final CampusLocation loc;
  final bool isSelected;

  const _LandmarkMedallion({required this.size, required this.loc, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final d = (size.width < size.height ? size.width : size.height).clamp(18.0, 34.0);
    return Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFFE08A), Color(0xFFD9A441)]),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: isSelected ? 3 : 1.6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isSelected ? 0.3 : 0.18),
            blurRadius: isSelected ? 10 : 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Icon(Icons.self_improvement_rounded, color: Colors.white, size: 15),
    );
  }
}

class _RoadPainter extends CustomPainter {
  final Map<int, List<int>> edges;
  final Map<int, CampusLocation> locById;
  final Offset Function(int id) projectLayout;
  final List<int>? routeIds;

  _RoadPainter({
    required this.edges,
    required this.locById,
    required this.projectLayout,
    required this.routeIds,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final roadOuter = Paint()
      ..color = const Color(0xFFD8D4C8)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final roadInner = Paint()
      ..color = const Color(0xFFF3F1EA)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final drawn = <String>{};
    edges.forEach((fromId, toIds) {
      if (!locById.containsKey(fromId)) return;
      final p1 = projectLayout(fromId);
      for (final toId in toIds) {
        final key = ([fromId, toId]..sort()).join('-');
        if (drawn.contains(key)) continue;
        drawn.add(key);
        if (!locById.containsKey(toId)) continue;
        final p2 = projectLayout(toId);
        canvas.drawLine(p1, p2, roadOuter);
        canvas.drawLine(p1, p2, roadInner);
      }
    });

    if (routeIds != null && routeIds!.length > 1) {
      final routeGlow = Paint()
        ..color = const Color(0xFF4F46E5).withValues(alpha: 0.25)
        ..strokeWidth = 10
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final routePaint = Paint()
        ..color = const Color(0xFF4F46E5)
        ..strokeWidth = 4.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final points = routeIds!.map(projectLayout).toList();
      for (var i = 0; i < points.length - 1; i++) {
        canvas.drawLine(points[i], points[i + 1], routeGlow);
        canvas.drawLine(points[i], points[i + 1], routePaint);
      }
      for (final p in points) {
        canvas.drawCircle(p, 5, Paint()..color = const Color(0xFF4F46E5));
        canvas.drawCircle(p, 5, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.5);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) => true;
}