import 'package:flutter/material.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/carousel_widget.dart';
import '../widgets/rounded_button.dart';
import '../widgets/bottom_nav_bar.dart';
import '../models/infographic.dart';
import 'usage_screen.dart';
import 'scan_screen.dart';
import '../utils/constants.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final infographics = InfographicData.getInfographics();

    return Scaffold(
      appBar: const CustomAppBar(title: AppConstants.appName),
      body: SafeArea( // Tambahkan SafeArea
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(), // Physics yang lebih baik
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  kToolbarHeight -
                  kBottomNavigationBarHeight -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Carousel Section
                  const SizedBox(height: 10),
                  const Text(
                    'Info & Edukasi',
                    style: AppConstants.titleTextStyle,
                  ),
                  const SizedBox(height: 10),
                  CarouselWidget(infographics: infographics),
                  
                  // Buttons Section
                  const SizedBox(height: 30), // Reduced from 40
                  const Text(
                    'Mulai Deteksi',
                    style: AppConstants.titleTextStyle,
                  ),
                  const SizedBox(height: 15), // Reduced from 20
                  
                  RoundedButton(
                    text: 'Cara Penggunaan',
                    icon: Icons.help_outline,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const UsageScreen()),
                      );
                    },
                    color: AppConstants.secondaryColor,
                  ),
                  
                  const SizedBox(height: 12), // Reduced from 15
                  
                  RoundedButton(
                    text: 'Scan Objek Sampah',
                    icon: Icons.camera_alt,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ScanScreen()),
                      );
                    },
                    color: AppConstants.primaryColor,
                  ),
                  
                  const SizedBox(height: 25), // Reduced from 30
                  
                  // Quick Tips Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppConstants.backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline,
                              color: AppConstants.accentColor,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Tips Cepat',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.textColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildTipItem('Pastikan objek sampah terlihat jelas'),
                        _buildTipItem('Gunakan pencahayaan yang cukup'),
                        _buildTipItem('Posisikan kamera sejajar dengan objek'),
                        _buildTipItem('Hindari objek yang tumpang tindih'),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20), // Tambahkan spacing di bawah
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4), // Reduced vertical padding
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle,
            color: AppConstants.primaryColor,
            size: 16,
          ),
          const SizedBox(width: 8), // Reduced from 10
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}