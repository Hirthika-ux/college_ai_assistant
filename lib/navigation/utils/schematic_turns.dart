import 'dart:math';
import 'package:flutter/material.dart';
import '../data/campus_data.dart';
import '../data/campus_layout.dart';

class NavStep {
  final String instruction;
  const NavStep(this.instruction);
}

class SchematicTurns {
  static double _bearing(Offset a, Offset b) {
    final dx = b.dx - a.dx;
    final dy = a.dy - b.dy;
    final angle = atan2(dx, dy) * 180 / pi;
    return (angle + 360) % 360;
  }

  static double _normalize(double angle) {
    double a = angle;
    while (a > 180) a -= 360;
    while (a < -180) a += 360;
    return a;
  }

  static String _nameOf(int id) {
    try {
      return campusLocations.firstWhere((l) => l.id == id).name;
    } catch (_) {
      return 'Location $id';
    }
  }

  static Offset _centerOf(int id) {
    final box = campusLayout[id];
    if (box == null) return Offset.zero;
    return box.center;
  }

  static List<NavStep> generate(List<int> routeIds) {
    if (routeIds.isEmpty) return const [];
    if (routeIds.length == 1) {
      return [NavStep('You are at ${_nameOf(routeIds.first)}')];
    }

    final points = routeIds.map(_centerOf).toList();
    final bearings = <double>[];
    for (int i = 0; i < points.length - 1; i++) {
      bearings.add(_bearing(points[i], points[i + 1]));
    }

    final steps = <NavStep>[
      NavStep('Start at ${_nameOf(routeIds.first)}'),
    ];

    for (int i = 0; i < bearings.length; i++) {
      final nextName = _nameOf(routeIds[i + 1]);
      if (i == 0) {
        steps.add(NavStep('Head towards $nextName'));
        continue;
      }
      final diff = _normalize(bearings[i] - bearings[i - 1]);
      if (diff.abs() < 25) {
        steps.add(NavStep('Continue straight to $nextName'));
      } else if (diff > 0) {
        steps.add(NavStep('Turn right towards $nextName'));
      } else {
        steps.add(NavStep('Turn left towards $nextName'));
      }
    }

    steps.add(NavStep('You have arrived at ${_nameOf(routeIds.last)}'));
    return steps;
  }
}
