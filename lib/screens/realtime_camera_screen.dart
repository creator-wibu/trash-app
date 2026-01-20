import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../widgets/custom_app_bar.dart';
import '../services/tflite_service.dart';
import '../services/camera_service.dart';
import '../models/detection_result.dart';
import '../widgets/detection_box.dart';

class RealtimeCameraScreen extends StatefulWidget {
  const RealtimeCameraScreen({super.key});

  @override
  State<RealtimeCameraScreen> createState() => _RealtimeCameraScreenState();
}

class _RealtimeCameraScreenState extends State<RealtimeCameraScreen> {
  // Services
  final CameraService _cameraService = CameraService();
  final TFLiteService _tfliteService = TFLiteService();
  
  // State variables
  bool _isLoading = true;
  bool _isModelReady = false;
  bool _isDetecting = false;
  String _statusMessage = 'Menyiapkan kamera...';
  
  // Detection variables
  List<DetectionResult> _detections = [];
  Timer? _detectionTimer;
  int _detectionCount = 0;
  
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }
  
  Future<void> _initializeApp() async {
    try {
      // 1. Inisialisasi kamera
      setState(() => _statusMessage = 'Menyiapkan kamera...');
      await _cameraService.initializeCamera();
      
      // 2. Load model TFLite
      setState(() => _statusMessage = 'Memuat model AI...');
      await _tfliteService.initializeModel();
      setState(() => _isModelReady = true);
      
      // 3. Mulai deteksi real-time
      setState(() {
        _isLoading = false;
        _statusMessage = 'Siap mendeteksi!';
      });
      
      // Mulai loop deteksi setiap 1 detik
      _startDetectionLoop();
      
      print('✅ Semua komponen berhasil diinisialisasi');
      
    } catch (e) {
      print('❌ Error inisialisasi: $e');
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error: ${e.toString()}';
      });
      
      // Tampilkan error dialog
      _showErrorDialog('Gagal Memulai', 'Tidak dapat mengakses kamera atau model AI');
    }
  }
  
  void _startDetectionLoop() {
    // Deteksi setiap 1 detik untuk real-time
    _detectionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isModelReady && !_isDetecting) {
        _runDetection();
      }
    });
  }
  
  Future<void> _runDetection() async {
    if (_isDetecting) return;
    
    setState(() => _isDetecting = true);
    
    try {
      // Ambil gambar dari kamera
      final imageBytes = await _cameraService.takePicture();
      if (imageBytes == null) return;
      
      // Dapatkan ukuran preview
      final previewSize = _cameraService.getPreviewSize();
      
      // Jalankan deteksi
      final detections = await _tfliteService.detectObjects(
        imageBytes,
        previewSize.width.toInt(),
        previewSize.height.toInt(),
      );
      
      // Update state
      setState(() {
        _detections = detections;
        _detectionCount = detections.length;
      });
      
    } catch (e) {
      print('❌ Error deteksi: $e');
    } finally {
      setState(() => _isDetecting = false);
    }
  }
  
  @override
  void dispose() {
    _detectionTimer?.cancel();
    _cameraService.dispose();
    _tfliteService.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Deteksi Real-time',
        showBackButton: true,
      ),
      body: _isLoading
          ? _buildLoadingScreen()
          : _buildCameraScreen(),
    );
  }
  
  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 20),
          Text(
            _statusMessage,
            style: const TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          if (_statusMessage.contains('Error'))
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali'),
            ),
        ],
      ),
    );
  }
  
  Widget _buildCameraScreen() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Camera Preview
        FutureBuilder<void>(
          future: _cameraService.initializeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return CameraPreview(_cameraService.controller);
            } else {
              return const Center(child: CircularProgressIndicator());
            }
          },
        ),
        
        // Detection Overlay
        _buildDetectionOverlay(),
        
        // Status Bar
        Positioned(
          top: 20,
          left: 20,
          right: 20,
          child: _buildStatusBar(),
        ),
        
        // Controls
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: _buildControls(),
        ),
        
        // Debug Info (hanya untuk development)
        if (_detections.isNotEmpty)
          Positioned(
            bottom: 120,
            left: 20,
            child: _buildDebugInfo(),
          ),
      ],
    );
  }
  
  Widget _buildDetectionOverlay() {
    if (_detections.isEmpty) return Container();
    
    final previewSize = _cameraService.getPreviewSize();
    final screenSize = MediaQuery.of(context).size;
    
    // Hitung skala
    final scaleX = screenSize.width / previewSize.width;
    final scaleY = screenSize.height / previewSize.height;
    
    return Stack(
      children: _detections.map((detection) {
        return DetectionBox(
          detection: detection,
          scaleX: scaleX,
          scaleY: scaleY,
        );
      }).toList(),
    );
  }
  
  Widget _buildStatusBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Status Model
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _isModelReady ? Colors.green : Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _isModelReady ? 'AI Aktif' : 'AI Loading',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          
          // Detection Count
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.8),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              '📦 $_detectionCount',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          
          // Detection Status
          Row(
            children: [
              if (_isDetecting)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              const SizedBox(width: 8),
              Text(
                _isDetecting ? 'Menganalisis...' : 'Siap',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildControls() {
    return Column(
      children: [
        // Mode Selection
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.camera, color: Colors.white, size: 16),
              SizedBox(width: 8),
              Text(
                'Mode Real-time',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Capture Button
        GestureDetector(
          onTap: () {
            _showDetectionResults();
          },
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              color: Colors.transparent,
            ),
            child: Center(
              child: Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: const Icon(
                  Icons.search,
                  size: 30,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 10),
        
        const Text(
          'Deteksi Objek',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Colors.black,
                blurRadius: 4,
                offset: Offset(1, 1),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Info Panel
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Arahkan kamera ke sampah untuk mendeteksi jenisnya secara otomatis',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildDebugInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Debug Info:',
            style: TextStyle(color: Colors.yellow, fontSize: 12),
          ),
          Text(
            'Detections: ${_detections.length}',
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
          if (_detections.isNotEmpty)
            ..._detections.map((d) => Text(
              '- ${d.label}: ${(d.confidence * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                color: d.boxColor,
                fontSize: 11,
              ),
            )),
        ],
      ),
    );
  }
  
  void _showDetectionResults() {
    if (_detections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada objek yang terdeteksi'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildResultsSheet(),
    );
  }
  
  Widget _buildResultsSheet() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 60,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          const Text(
            'Hasil Deteksi',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 10),
          
          Text(
            'Ditemukan ${_detections.length} jenis sampah',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          
          const SizedBox(height: 20),
          
          // List detections
          ..._detections.map((detection) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Text(
                  DetectionResult.getIconByLabel(detection.label),
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(
                  detection.label.toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: detection.boxColor,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Akurasi: ${(detection.confidence * 100).toStringAsFixed(1)}%',
                    ),
                    Text(
                      DetectionResult.getDisposalMethod(detection.label),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                trailing: Text(
                  '${(detection.confidence * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: detection.boxColor,
                  ),
                ),
              ),
            );
          }),
          
          const SizedBox(height: 20),
          
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: Colors.green,
            ),
            child: const Text(
              'OK, LANJUTKAN DETEKSI',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kembali'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Tutup dialog
              _initializeApp(); // Coba lagi
            },
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}