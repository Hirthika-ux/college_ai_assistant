// lib/navigation/utils/campus_router.dart

import 'package:collection/collection.dart';
import 'package:latlong2/latlong.dart';

import '../models/campus_location.dart';
import '../data/campus_data.dart';
import '../data/campus_paths.dart';

class CampusRouter {
  static const Distance _distance = Distance();

  static CampusLocation _nearestLocation(LatLng point) {
    return campusLocations.reduce((a, b) {
      final da = _distance(point, LatLng(a.lat, a.lng));
      final db = _distance(point, LatLng(b.lat, b.lng));
      return da < db ? a : b;
    });
  }

  static LatLng _pointOf(int id) {
    final loc = campusLocations.firstWhere((l) => l.id == id);
    return LatLng(loc.lat, loc.lng);
  }

  /// Returns only the ordered campus location IDs.
  ///
  /// Example:
  /// [24, 15, 26, 13, 14]
  static List<int>? buildRouteIds(LatLng start, LatLng end) {
    if (campusLocations.isEmpty) return null;

    final startLoc = _nearestLocation(start);
    final endLoc = _nearestLocation(end);

    final dist = <int, double>{
      for (final loc in campusLocations) loc.id: double.infinity,
    };

    final prev = <int, int?>{};
    final visited = <int>{};

    final queue = PriorityQueue<int>(
      (a, b) => dist[a]!.compareTo(dist[b]!),
    );

    dist[startLoc.id] = 0;
    queue.add(startLoc.id);

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();

      if (visited.contains(current)) continue;

      visited.add(current);

      if (current == endLoc.id) break;

      for (final next in campusPathEdges[current] ?? const <int>[]) {
        final newDistance =
            dist[current]! +
            _distance(
              _pointOf(current),
              _pointOf(next),
            );

        if (newDistance < (dist[next] ?? double.infinity)) {
          dist[next] = newDistance;
          prev[next] = current;
          queue.add(next);
        }
      }
    }

    final path = <int>[];

    int? node = endLoc.id;

    while (node != null) {
      path.insert(0, node);
      node = prev[node];
    }

    if (path.isEmpty || path.first != startLoc.id) {
      return [startLoc.id, endLoc.id];
    }

    return path;
  }

  /// Builds the actual LatLng route.
  static List<LatLng>? buildRoute(
    LatLng start,
    LatLng end,
  ) {
    final ids = buildRouteIds(start, end);

    if (ids == null || ids.isEmpty) {
      return null;
    }

    return [
      start,
      ...ids.map(_pointOf),
      end,
    ];
  }

  /// Calculates total walking distance.
  static double routeDistanceMeters(
    List<LatLng> route,
  ) {
    double total = 0;

    for (var i = 0; i < route.length - 1; i++) {
      total += _distance(
        route[i],
        route[i + 1],
      );
    }

    return total;
  }
}