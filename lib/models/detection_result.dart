import 'package:flutter/material.dart';

class DetectionResult {
  final String label;
  final double confidence;
  final Rect boundingBox;
  final Color boxColor;

  DetectionResult({
    required this.label,
    required this.confidence,
    required this.boundingBox,
    required this.boxColor,
  });

  // Helper untuk mendapatkan warna berdasarkan label
  static Color getColorByLabel(String label) {
    if (label.toLowerCase().contains('organik')) {
      return Colors.green;
    } else if (label.toLowerCase().contains('anorganik')) {
      return Colors.blue;
    }
    return Colors.orange;
  }

  // Helper untuk mendapatkan icon berdasarkan label
  static String getIconByLabel(String label) {
    if (label.toLowerCase().contains('organik')) {
      return '🍂';
    } else if (label.toLowerCase().contains('anorganik')) {
      return '♻️';
    }
    return '📦';
  }

  // Helper untuk mendapatkan cara pembuangan
  static String getDisposalMethod(String label) {
    if (label.toLowerCase().contains('organik')) {
      return 'Dapat dijadikan kompos atau pupuk organik';
    } else if (label.toLowerCase().contains('anorganik')) {
      return 'Pisahkan dan masukkan ke tempat sampah daur ulang';
    }
    return 'Periksa jenis sampah lebih lanjut';
  }
}