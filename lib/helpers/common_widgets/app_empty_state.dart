import 'package:flutter/material.dart';
import '../../app_colors/app_colors.dart';

/// Reusable empty-state widget: circular icon badge + title + optional subtitle.
///
/// Used whenever a list or detail screen has no data to show.
///
/// ```dart
/// AppEmptyState(
///   icon: Iconsax.document,
///   message: 'No items found',
///   subtitle: 'Check back later',
/// )
/// ```
class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String subtitle;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.subtitle = '',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: AppColors.primaryColor),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.greyShade500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
