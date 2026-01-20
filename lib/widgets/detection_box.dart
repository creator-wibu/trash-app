import 'package:flutter/material.dart';
import '../models/detection_result.dart';

class DetectionBox extends StatelessWidget {
  final DetectionResult detection;
  final double scaleX;
  final double scaleY;
  
  const DetectionBox({
    super.key,
    required this.detection,
    required this.scaleX,
    required this.scaleY,
  });
  
  @override
  Widget build(BuildContext context) {
    // Skala bounding box ke ukuran layar
    final left = detection.boundingBox.left * scaleX;
    final top = detection.boundingBox.top * scaleY;
    final width = detection.boundingBox.width * scaleX;
    final height = detection.boundingBox.height * scaleY;
    
    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          border: Border.all(
            color: detection.boxColor,
            width: 3.0,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Stack(
          children: [
            // Label dengan background
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: detection.boxColor.withOpacity(0.9),
                  borderRadius: const BorderRadius.only(
                    bottomRight: Radius.circular(4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DetectionResult.getIconByLabel(detection.label),
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${detection.label} ${(detection.confidence * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}