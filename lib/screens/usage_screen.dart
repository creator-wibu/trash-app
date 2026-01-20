import 'package:flutter/material.dart';
import '../widgets/custom_app_bar.dart';
import '../utils/constants.dart';

class UsageScreen extends StatelessWidget {
  const UsageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Cara Penggunaan',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.play_circle_filled,
                      color: AppConstants.primaryColor,
                      size: 40,
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Panduan Lengkap',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.primaryColor,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Ikuti langkah-langkah berikut untuk menggunakan aplikasi',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppConstants.textSecondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 25),
              
              // Steps
              _buildStepItem(
                number: 1,
                icon: Icons.open_in_browser,
                title: 'Buka Aplikasi',
                description: 'Buka aplikasi Waste Detector di perangkat Anda',
              ),
              _buildStepItem(
                number: 2,
                icon: Icons.touch_app,
                title: 'Tekan Tombol Scan',
                description: 'Pilih tombol "Scan Objek Sampah" di halaman beranda',
              ),
              _buildStepItem(
                number: 3,
                icon: Icons.camera_alt,
                title: 'Ambil Gambar',
                description: 'Gunakan kamera untuk mengambil foto sampah yang ingin dideteksi',
              ),
              _buildStepItem(
                number: 4,
                icon: Icons.timer,
                title: 'Tunggu Hasil',
                description: 'Tunggu proses deteksi selesai. Sistem akan menganalisis jenis sampah',
              ),
              _buildStepItem(
                number: 5,
                icon: Icons.visibility,
                title: 'Lihat Hasil',
                description: 'Dapatkan informasi tentang jenis sampah dan cara pembuangannya',
              ),
              
              const SizedBox(height: 25),
              
              // Tips Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.amber[700],
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Tips Penggunaan Optimal',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildTipRow('Pastikan objek dalam kondisi fokus'),
                    _buildTipRow('Gunakan pencahayaan yang baik'),
                    _buildTipRow('Ambil gambar dari berbagai sudut'),
                    _buildTipRow('Hindari gambar blur atau gelap'),
                    _buildTipRow('Satu gambar untuk satu jenis sampah'),
                  ],
                ),
              ),
              
              const SizedBox(height: 20), // Tambahkan spacing di bawah
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepItem({
    required int number,
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16), // Reduced from 20
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppConstants.primaryColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      color: AppConstants.primaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppConstants.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipRow(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3), // Reduced padding
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline,
            color: Colors.amber[700],
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Colors.amber[800],
              ),
            ),
          ),
        ],
      ),
    );
  }
}