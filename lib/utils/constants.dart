import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'Waste Detector';
  static const String logoPath = 'assets/images/logo.png';
  
  // Colors
  static const Color primaryColor = Color(0xFF4CAF50);
  static const Color secondaryColor = Color(0xFF8BC34A);
  static const Color accentColor = Color(0xFFFF9800);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color textColor = Colors.black87;
  static const Color textSecondaryColor = Colors.black54;
  
  // Text Styles
  static const TextStyle appBarTextStyle = TextStyle(
    color: textColor,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );
  
  static const TextStyle titleTextStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: textColor,
  );
  
  static const TextStyle bodyTextStyle = TextStyle(
    fontSize: 16,
    color: textSecondaryColor,
  );
  
  static const TextStyle buttonTextStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );
}

// Hapus bagian IconData dari AppConstants dan buat class terpisah
class AppIcons {
  static const IconData home = Icons.home;
  static const IconData info = Icons.info;
  static const IconData camera = Icons.camera_alt;
  static const IconData help = Icons.help_outline;
  static const IconData back = Icons.arrow_back;
  static const IconData gallery = Icons.photo_library;
  static const IconData history = Icons.history;
  static const IconData search = Icons.search;
  static const IconData check = Icons.check_circle;
  static const IconData bulb = Icons.lightbulb_outline;
  static const IconData school = Icons.school;
  static const IconData arrowRight = Icons.chevron_right;
  static const IconData photoCamera = Icons.photo_camera;
  static const IconData playCircle = Icons.play_circle_filled;
  static const IconData openBrowser = Icons.open_in_browser;
  static const IconData touch = Icons.touch_app;
  static const IconData timer = Icons.timer;
  static const IconData visibility = Icons.visibility;
  static const IconData star = Icons.star;
  static const IconData checkOutline = Icons.check_circle_outline;
  static const IconData person = Icons.person;
  static const IconData email = Icons.email;
  static const IconData language = Icons.language;
  static const IconData recycling = Icons.recycling;
}