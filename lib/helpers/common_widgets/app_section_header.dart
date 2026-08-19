import 'package:flutter/material.dart';
import '../../app_colors/app_colors.dart';

/// Reusable section heading: small icon badge (rounded square) + title text.
///
/// Used to introduce content sections inside cards or screen bodies.
///
/// ```dart
/// AppSectionHeader(icon: Iconsax.document_text, title: 'About')
/// ```
class AppSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const AppSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.color = AppColors.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: AppColors.primaryColor),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
