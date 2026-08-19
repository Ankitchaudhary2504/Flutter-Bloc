import 'package:flutter/material.dart';
import '../../app_colors/app_colors.dart';

/// Temporary centered placeholder used in tabs/screens not yet implemented.
class AppTabPlaceholder extends StatelessWidget {
  final IconData icon;
  final String label;

  const AppTabPlaceholder({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.greyShade300),
          const SizedBox(height: 16),
          Text(
            label,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.greyShade500,
            ),
          ),
        ],
      ),
    );
  }
}
