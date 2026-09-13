import 'package:flutter/material.dart';

enum CampusLocationType {
  hostel,
  academic,
  facility,
  admin,
  nature,
  sports,
  gate,
}

extension CampusLocationTypeX on CampusLocationType {
  String get label {
    switch (this) {
      case CampusLocationType.gate:
        return 'Gate';
      case CampusLocationType.admin:
        return 'Admin';
      case CampusLocationType.academic:
        return 'Academic';
      case CampusLocationType.facility:
        return 'Facility';
      case CampusLocationType.nature:
        return 'Nature';
      case CampusLocationType.sports:
        return 'Sports';
      case CampusLocationType.hostel:
        return 'Hostel';
    }
  }

  Color get color {
    switch (this) {
      case CampusLocationType.gate:
        return const Color(0xFF06B6D4);
      case CampusLocationType.admin:
        return const Color(0xFFEF4444);
      case CampusLocationType.academic:
        return const Color(0xFF6366F1);
      case CampusLocationType.facility:
        return const Color(0xFFF59E0B);
      case CampusLocationType.nature:
        return const Color(0xFF10B981);
      case CampusLocationType.sports:
        return const Color(0xFF8B5CF6);
      case CampusLocationType.hostel:
        return const Color(0xFFEC4899);
    }
  }

  IconData get icon {
    switch (this) {
      case CampusLocationType.gate:
        return Icons.meeting_room_rounded;
      case CampusLocationType.admin:
        return Icons.admin_panel_settings_rounded;
      case CampusLocationType.academic:
        return Icons.school_rounded;
      case CampusLocationType.facility:
        return Icons.business_rounded;
      case CampusLocationType.nature:
        return Icons.park_rounded;
      case CampusLocationType.sports:
        return Icons.sports_tennis_rounded;
      case CampusLocationType.hostel:
        return Icons.hotel_rounded;
    }
  }
}

class CampusLocation {
  final int id;
  final String name;
  final CampusLocationType type;
  final double lat;
  final double lng;

  const CampusLocation({
    required this.id,
    required this.name,
    required this.type,
    required this.lat,
    required this.lng,
  });
}
