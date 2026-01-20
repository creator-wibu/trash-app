import 'package:flutter/material.dart';

class WasteCategory {
  final String name;
  final String icon;
  final Color color;
  final String description;
  final String disposalMethod;

  WasteCategory({
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
    required this.disposalMethod,
  });

  static List<WasteCategory> get categories => [
    WasteCategory(
      name: 'Organik',
      icon: '🍂',
      color: Colors.green,
      description: 'Sampah yang dapat terurai secara alami',
      disposalMethod: 'Bisa dijadikan kompos atau pupuk organik',
    ),
    WasteCategory(
      name: 'Anorganik',
      icon: '♻️',
      color: Colors.blue,
      description: 'Sampah yang tidak dapat terurai secara alami',
      disposalMethod: 'Pisahkan dan daur ulang sesuai jenisnya',
    ),
  ];
}