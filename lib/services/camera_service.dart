import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraService {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  bool _isCameraReady = false;
  
  Future<void> initializeCamera() async {
    try {
      print('📷 Mencoba mengakses kamera...');
      
      // Dapatkan daftar kamera yang tersedia
      final cameras = await availableCameras();
      
      if (cameras.isEmpty) {
        throw Exception('Tidak ada kamera yang tersedia');
      }
      
      // Gunakan kamera belakang (biasanya yang pertama)
      final firstCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      
      print('✅ Kamera ditemukan: ${firstCamera.name}');
      
      // Inisialisasi controller
      _controller = CameraController(
        firstCamera,
        ResolutionPreset.medium, // Gunakan medium untuk performa lebih baik
        enableAudio: false,
      );
      
      _initializeControllerFuture = _controller.initialize();
      await _initializeControllerFuture;
      
      _isCameraReady = true;
      print('🎉 Kamera berhasil diinisialisasi!');
      
    } catch (e) {
      print('❌ Error menginisialisasi kamera: $e');
      _isCameraReady = false;
      rethrow;
    }
  }
  
  CameraController get controller => _controller;
  bool get isCameraReady => _isCameraReady;
  Future<void> get initializeFuture => _initializeControllerFuture;
  
  // Ambil gambar sebagai Uint8List
  Future<Uint8List?> takePicture() async {
    if (!_isCameraReady) {
      print('⚠️ Kamera belum siap');
      return null;
    }
    
    try {
      print('📸 Mengambil gambar...');
      
      // Ambil gambar
      final image = await _controller.takePicture();
      
      // Baca file sebagai bytes
      final imageFile = File(image.path);
      final imageBytes = await imageFile.readAsBytes();
      
      // Hapus file temporary
      await imageFile.delete();
      
      print('✅ Gambar berhasil diambil: ${imageBytes.length} bytes');
      return Uint8List.fromList(imageBytes);
      
    } catch (e) {
      print('❌ Error mengambil gambar: $e');
      return null;
    }
  }
  
  // Dapatkan preview size
  Size getPreviewSize() {
    if (_isCameraReady) {
      return _controller.value.previewSize ?? const Size(640, 480);
    }
    return const Size(640, 480);
  }
  
  // Dispose resources
  void dispose() {
    if (_isCameraReady) {
      _controller.dispose();
      _isCameraReady = false;
      print('🧹 Kamera disposed');
    }
  }
}