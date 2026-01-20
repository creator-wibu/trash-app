import 'package:flutter/material.dart';
import '../utils/constants.dart';

class RoundedButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;
  final Color textColor;
  final bool isFullWidth;

  const RoundedButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onPressed,
    this.color = AppConstants.primaryColor,
    this.textColor = Colors.white,
    this.isFullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        elevation: 3,
        minimumSize: isFullWidth ? const Size(double.infinity, 50) : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24),
          const SizedBox(width: 10),
          Text(
            text,
            style: AppConstants.buttonTextStyle,
          ),
        ],
      ),
    );
  }
}