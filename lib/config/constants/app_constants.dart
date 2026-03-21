import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'UrbanServe';
  static const String appTagline = 'Home Services at Your Doorstep';

  static const List<Map<String, dynamic>> serviceCategories = [
    {'name': 'Plumbing', 'icon': Icons.plumbing, 'emoji': '🔧'},
    {'name': 'Electrical', 'icon': Icons.electrical_services, 'emoji': '⚡'},
    {'name': 'Cleaning', 'icon': Icons.cleaning_services, 'emoji': '🧹'},
    {'name': 'Mechanical', 'icon': Icons.build, 'emoji': '⚙️'},
    {'name': 'Painting', 'icon': Icons.format_paint, 'emoji': '🎨'},
    {'name': 'Carpentry', 'icon': Icons.carpenter, 'emoji': '🪚'},
    {'name': 'AC Repair', 'icon': Icons.ac_unit, 'emoji': '❄️'},
    {'name': 'Appliance Repair', 'icon': Icons.power, 'emoji': '🔌'},
  ];

  static const int splashDurationSeconds = 2;
  static const int searchDebounceMs = 500;
  static const int maxPhotoUpload = 3;
  static const double defaultServiceRadius = 10.0; // km
}
