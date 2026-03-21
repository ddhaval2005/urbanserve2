import 'package:flutter/material.dart';

enum ServiceCategory {
  plumbing,
  electrical,
  cleaning,
  mechanical,
  painting,
  carpentry,
  acRepair,
  applianceRepair;

  String get displayName {
    switch (this) {
      case ServiceCategory.plumbing:
        return 'Plumbing';
      case ServiceCategory.electrical:
        return 'Electrical';
      case ServiceCategory.cleaning:
        return 'Cleaning';
      case ServiceCategory.mechanical:
        return 'Mechanical';
      case ServiceCategory.painting:
        return 'Painting';
      case ServiceCategory.carpentry:
        return 'Carpentry';
      case ServiceCategory.acRepair:
        return 'AC Repair';
      case ServiceCategory.applianceRepair:
        return 'Appliance Repair';
    }
  }

  IconData get icon {
    switch (this) {
      case ServiceCategory.plumbing:
        return Icons.plumbing;
      case ServiceCategory.electrical:
        return Icons.electrical_services;
      case ServiceCategory.cleaning:
        return Icons.cleaning_services;
      case ServiceCategory.mechanical:
        return Icons.build;
      case ServiceCategory.painting:
        return Icons.format_paint;
      case ServiceCategory.carpentry:
        return Icons.carpenter;
      case ServiceCategory.acRepair:
        return Icons.ac_unit;
      case ServiceCategory.applianceRepair:
        return Icons.power;
    }
  }

  String get emoji {
    switch (this) {
      case ServiceCategory.plumbing:
        return '🔧';
      case ServiceCategory.electrical:
        return '⚡';
      case ServiceCategory.cleaning:
        return '🧹';
      case ServiceCategory.mechanical:
        return '⚙️';
      case ServiceCategory.painting:
        return '🎨';
      case ServiceCategory.carpentry:
        return '🪚';
      case ServiceCategory.acRepair:
        return '❄️';
      case ServiceCategory.applianceRepair:
        return '🔌';
    }
  }

  static ServiceCategory fromString(String value) {
    return ServiceCategory.values.firstWhere(
      (e) => e.name == value || e.displayName == value,
      orElse: () => ServiceCategory.plumbing,
    );
  }
}
