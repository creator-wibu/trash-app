import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import '../models/detection_result.dart';
import 'package:image/image.dart' as img;

class TFLiteService {
  static const String modelFile = 'assets/models/model.tflite';
  static const String labelsFile = 'assets/models/labels.txt';
  
  static const int inputSize = 640;
  static const int numChannels = 3;
  static const double confidenceThreshold = 0.5;
  static const double nmsThreshold = 0.45;
  
  bool isModelLoaded = false;
  List<String> labels = [];
  Interpreter? _interpreter;
  
  late List<int> inputShape;
  late List<int> outputShape;
  
  // Cache untuk meningkatkan performa
  Float32List? _cachedInputBuffer;
  Float32List? _cachedOutputBuffer;
  List<List<List<List<double>>>>? _cachedInputTensor;
  
  // Inisialisasi model
  Future<void> initializeModel() async {
    try {
      print('🔄 Memulai loading model TFLite...');
      
      // Load labels
      final labelData = await rootBundle.loadString(labelsFile);
      labels = labelData.split('\n')
          .where((label) => label.trim().isNotEmpty)
          .toList();
      print('✅ Labels berhasil diload: $labels');
      
      // Load model dengan optimasi
      final interpreterOptions = InterpreterOptions()..threads = 2;
      
      _interpreter = await Interpreter.fromAsset(modelFile, options: interpreterOptions);
      
      // Dapatkan info model
      _getModelInfo();
      
      // Allocate buffer cache
      _cachedInputBuffer = Float32List(inputSize * inputSize * numChannels);
      final outputSize = outputShape.reduce((a, b) => a * b);
      _cachedOutputBuffer = Float32List(outputSize);
      
      isModelLoaded = true;
      print('🎉 Model YOLOv11 berhasil diinisialisasi!');
      print('   Input shape: $inputShape');
      print('   Output shape: $outputShape');
      
    } catch (e) {
      print('❌ Error loading model: $e');
      isModelLoaded = false;
      rethrow;
    }
  }
  
  void _getModelInfo() {
    if (_interpreter == null) throw Exception('Interpreter belum diinisialisasi');
    
    final inputTensor = _interpreter!.getInputTensors()[0];
    inputShape = inputTensor.shape.cast<int>().toList();
    
    final outputTensor = _interpreter!.getOutputTensors()[0];
    outputShape = outputTensor.shape.cast<int>().toList();
  }
  
  // Fungsi utama untuk deteksi dengan optimasi performa
  Future<List<DetectionResult>> detectObjects(
    Uint8List imageBytes,
    int imageWidth,
    int imageHeight,
  ) async {
    if (!isModelLoaded || _interpreter == null) {
      await initializeModel();
    }
    
    try {
      // Preprocess image dengan optimasi
      final inputTensor = await _fastPreprocessImage(imageBytes);
      
      // Run inference cepat
      final output = await _fastInference(inputTensor);
      
      // Parse hasil dengan algoritma yang lebih cepat
      final detections = _fastParseYOLOv11Output(output, imageWidth, imageHeight);
      
      return detections;
      
    } catch (e) {
      print('❌ Error during detection: $e');
      return [];
    }
  }
  
  // Fast preprocessing tanpa menggunakan banyak memory allocation
  Future<List<List<List<List<double>>>>> _fastPreprocessImage(
    Uint8List imageBytes,
  ) async {
    try {
      final image = img.decodeImage(imageBytes);
      if (image == null) throw Exception('Gagal decode image');
      
      // Fast resize tanpa padding untuk performa lebih baik
      final resized = img.copyResize(
        image, 
        width: inputSize, 
        height: inputSize,
        interpolation: img.Interpolation.linear
      );
      
      // Normalisasi langsung ke buffer cached
      _normalizeImageFast(resized);
      
      return _cachedInputTensor ??= List.generate(
        1,
        (_) => List.generate(
          inputSize,
          (h) => List.generate(
            inputSize,
            (w) => List.generate(
              numChannels,
              (c) => 0.0,
            ),
          ),
        ),
      );
      
    } catch (e) {
      print('❌ Fast preprocessing error: $e');
      rethrow;
    }
  }
  
  // Normalisasi image yang lebih cepat
  void _normalizeImageFast(img.Image image) {
    final buffer = _cachedInputBuffer;
    if (buffer == null) return;
    
    var index = 0;
    for (var y = 0; y < inputSize; y++) {
      for (var x = 0; x < inputSize; x++) {
        final pixel = image.getPixel(x, y);
        // BGR format untuk YOLOv11 (lebih cepat dengan akses langsung)
        buffer[index++] = pixel.b / 255.0; // B
        buffer[index++] = pixel.g / 255.0; // G
        buffer[index++] = pixel.r / 255.0; // R
      }
    }
  }
  
  // Fast inference dengan buffer yang sudah di-cache
  Future<List<dynamic>> _fastInference(
    List<List<List<List<double>>>> input
  ) async {
    if (_interpreter == null || _cachedInputBuffer == null || _cachedOutputBuffer == null) {
      throw Exception('Model atau buffer tidak siap');
    }
    
    try {
      // Convert input ke buffer
      _convertInputToBuffer(input);
      
      // Run inference dengan buffer yang sudah dialokasikan
      _interpreter!.run(_cachedInputBuffer!, _cachedOutputBuffer!);
      
      // Parsing output langsung dari buffer untuk menghindari konversi
      final result = _parseFromBuffer(_cachedOutputBuffer!);
      
      return result;
      
    } catch (e) {
      print('❌ Fast inference error: $e');
      rethrow;
    }
  }
  
  // Convert input tensor ke buffer lebih cepat
  void _convertInputToBuffer(List<List<List<List<double>>>> input) {
    final buffer = _cachedInputBuffer;
    if (buffer == null) return;
    
    var index = 0;
    for (var h = 0; h < inputSize; h++) {
      for (var w = 0; w < inputSize; w++) {
        for (var c = 0; c < numChannels; c++) {
          buffer[index++] = input[0][h][w][c];
        }
      }
    }
  }
  
  // Fast parsing dari buffer langsung
  List<DetectionResult> _fastParseYOLOv11Output(
    List<dynamic> output,
    int imageWidth,
    int imageHeight,
  ) {
    try {
      if (outputShape.length != 3) {
        print('⚠️ Output shape tidak didukung: $outputShape');
        return [];
      }
      
      // Deteksi format otomatis
      final numBoxes = outputShape[1] > outputShape[2] ? outputShape[2] : outputShape[1];
      final featureSize = outputShape[1] > outputShape[2] ? outputShape[1] : outputShape[2];
      final numClasses = featureSize - 5;
      
      if (numClasses != labels.length) {
        print('⚠️ Jumlah class tidak sesuai: $numClasses vs ${labels.length}');
        return [];
      }
      
      final List<Map<String, dynamic>> rawDetections = [];
      
      // Parsing yang lebih efisien
      for (var i = 0; i < numBoxes; i++) {
        double x, y, w, h, confidence;
        
        if (outputShape[1] > outputShape[2]) {
          // Format: [1, features, boxes]
          x = (output[0][0][i] as num).toDouble();
          y = (output[0][1][i] as num).toDouble();
          w = (output[0][2][i] as num).toDouble();
          h = (output[0][3][i] as num).toDouble();
          confidence = (output[0][4][i] as num).toDouble();
        } else {
          // Format: [1, boxes, features]
          x = (output[0][i][0] as num).toDouble();
          y = (output[0][i][1] as num).toDouble();
          w = (output[0][i][2] as num).toDouble();
          h = (output[0][i][3] as num).toDouble();
          confidence = (output[0][i][4] as num).toDouble();
        }
        
        if (confidence < confidenceThreshold) continue;
        
        // Cari class dengan score tertinggi
        var maxScore = 0.0;
        var classId = 0;
        
        for (var c = 0; c < numClasses; c++) {
          double classScore;
          if (outputShape[1] > outputShape[2]) {
            classScore = (output[0][5 + c][i] as num).toDouble();
          } else {
            classScore = (output[0][i][5 + c] as num).toDouble();
          }
          
          if (classScore > maxScore) {
            maxScore = classScore;
            classId = c;
          }
        }
        
        final totalScore = confidence * maxScore;
        if (totalScore > confidenceThreshold) {
          rawDetections.add({
            'x': x,
            'y': y,
            'w': w,
            'h': h,
            'confidence': totalScore,
            'classId': classId,
          });
        }
      }
      
      return _fastConvertDetections(rawDetections, imageWidth, imageHeight);
      
    } catch (e) {
      print('❌ Fast parsing error: $e');
      return [];
    }
  }
  
  // Parsing langsung dari buffer (lebih cepat)
  List<dynamic> _parseFromBuffer(Float32List buffer) {
    if (outputShape.length != 3) return [];
    
    final numBoxes = outputShape[1] > outputShape[2] ? outputShape[2] : outputShape[1];
    final featureSize = outputShape[1] > outputShape[2] ? outputShape[1] : outputShape[2];
    
    final result = List.generate(1, (_) => 
      List.generate(
        outputShape[1] > outputShape[2] ? featureSize : numBoxes,
        (i) => List.generate(
          outputShape[1] > outputShape[2] ? numBoxes : featureSize,
          (j) {
            final index = i * (outputShape[1] > outputShape[2] ? numBoxes : featureSize) + j;
            return index < buffer.length ? buffer[index] : 0.0;
          },
        ),
      ),
    );
    
    return result;
  }
  
  // Fast conversion detections
  List<DetectionResult> _fastConvertDetections(
    List<Map<String, dynamic>> rawDetections,
    int imageWidth,
    int imageHeight,
  ) {
    if (rawDetections.isEmpty) return [];
    
    // Fast NMS
    final filtered = _fastNMS(rawDetections);
    
    final List<DetectionResult> detections = [];
    
    for (var detection in filtered) {
      try {
        final bbox = _fastConvertBoundingBox(
          detection['x'] as double,
          detection['y'] as double,
          detection['w'] as double,
          detection['h'] as double,
          imageWidth,
          imageHeight,
        );
        
        // Skip jika bounding box terlalu kecil
        if (bbox.width < 20 || bbox.height < 20) continue;
        
        final label = _getLabelById(detection['classId'] as int);
        
        detections.add(DetectionResult(
          label: label,
          confidence: detection['confidence'] as double,
          boundingBox: bbox,
          boxColor: _getColorByLabel(label),
        ));
        
      } catch (e) {
        // Skip error detections
        continue;
      }
    }
    
    return detections;
  }
  
  // Fast bounding box conversion tanpa padding adjustment
  Rect _fastConvertBoundingBox(
    double xCenterNorm,
    double yCenterNorm,
    double widthNorm,
    double heightNorm,
    int originalWidth,
    int originalHeight,
  ) {
    // Convert langsung tanpa padding adjustment (lebih cepat)
    final xCenter = xCenterNorm * originalWidth;
    final yCenter = yCenterNorm * originalHeight;
    final width = widthNorm * originalWidth;
    final height = heightNorm * originalHeight;
    
    final left = (xCenter - width / 2).clamp(0.0, originalWidth.toDouble());
    final top = (yCenter - height / 2).clamp(0.0, originalHeight.toDouble());
    final right = (xCenter + width / 2).clamp(0.0, originalWidth.toDouble());
    final bottom = (yCenter + height / 2).clamp(0.0, originalHeight.toDouble());
    
    return Rect.fromLTRB(left, top, right, bottom);
  }
  
  // Fast NMS algorithm
  List<Map<String, dynamic>> _fastNMS(List<Map<String, dynamic>> detections) {
    if (detections.length <= 1) return detections;
    
    // Sort by confidence
    detections.sort((a, b) => (b['confidence'] as double).compareTo(a['confidence'] as double));
    
    final List<Map<String, dynamic>> filtered = [];
    final suppressed = List<bool>.filled(detections.length, false);
    
    for (var i = 0; i < detections.length; i++) {
      if (suppressed[i]) continue;
      filtered.add(detections[i]);
      
      for (var j = i + 1; j < detections.length; j++) {
        if (suppressed[j]) continue;
        
        // Fast IoU calculation
        final iou = _fastIoU(detections[i], detections[j]);
        if (iou > nmsThreshold) {
          suppressed[j] = true;
        }
      }
    }
    
    return filtered;
  }
  
  // Fast IoU calculation
  double _fastIoU(Map<String, dynamic> box1, Map<String, dynamic> box2) {
    final x1 = box1['x'] as double;
    final y1 = box1['y'] as double;
    final w1 = box1['w'] as double;
    final h1 = box1['h'] as double;
    
    final x2 = box2['x'] as double;
    final y2 = box2['y'] as double;
    final w2 = box2['w'] as double;
    final h2 = box2['h'] as double;
    
    final left1 = x1 - w1 / 2;
    final top1 = y1 - h1 / 2;
    final right1 = x1 + w1 / 2;
    final bottom1 = y1 + h1 / 2;
    
    final left2 = x2 - w2 / 2;
    final top2 = y2 - h2 / 2;
    final right2 = x2 + w2 / 2;
    final bottom2 = y2 + h2 / 2;
    
    final interLeft = left1 > left2 ? left1 : left2;
    final interTop = top1 > top2 ? top1 : top2;
    final interRight = right1 < right2 ? right1 : right2;
    final interBottom = bottom1 < bottom2 ? bottom1 : bottom2;
    
    if (interRight <= interLeft || interBottom <= interTop) return 0.0;
    
    final interArea = (interRight - interLeft) * (interBottom - interTop);
    final area1 = w1 * h1;
    final area2 = w2 * h2;
    
    return interArea / (area1 + area2 - interArea + 1e-6);
  }
  
  // Helper functions
  String _getLabelById(int classId) {
    return (classId >= 0 && classId < labels.length) ? labels[classId] : 'unknown';
  }
  
  Color _getColorByLabel(String label) {
    final lowerLabel = label.toLowerCase();
    if (lowerLabel.contains('organic')) return Colors.green.withOpacity(0.7);
    if (lowerLabel.contains('anorganic')) return Colors.blue.withOpacity(0.7);
    return Colors.red.withOpacity(0.7);
  }
  
  // Deteksi test untuk debugging
  // ignore: unused_element
  List<DetectionResult> _getTestDetections(int imageWidth, int imageHeight) {
    final random = DateTime.now().millisecondsSinceEpoch % 100;
    
    final List<DetectionResult> detections = [];
    
    // Coba semua label
    for (var i = 0; i < labels.length; i++) {
      final confidence = 0.7 + (random % 30) / 100.0;
      
      // Posisi acak untuk setiap objek
      final left = (i * 0.3 + 0.1) * imageWidth;
      final top = (0.2 + i * 0.25) * imageHeight;
      final width = imageWidth * 0.25;
      final height = imageHeight * 0.25;
      
      detections.add(DetectionResult(
        label: labels[i],
        confidence: confidence,
        boundingBox: Rect.fromLTWH(left, top, width, height),
        boxColor: _getColorByLabel(labels[i]),
      ));
    }
    
    return detections;
  }
  
  // Cleanup
  Future<void> dispose() async {
    try {
      _interpreter?.close();
      _interpreter = null;
      isModelLoaded = false;
      _cachedInputBuffer = null;
      _cachedOutputBuffer = null;
      _cachedInputTensor = null;
    } catch (e) {
      print('❌ Error disposing model: $e');
    }
  }
}