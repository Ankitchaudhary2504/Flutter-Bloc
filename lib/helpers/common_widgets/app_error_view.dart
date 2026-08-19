import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../app_colors/app_colors.dart';

/// Reusable error-state widget: danger icon + message text + optional retry button.
///
/// Used inside any screen body when an API call fails. Does NOT contain its
/// own Scaffold — wrap in one if you need an AppBar.
///
/// ```dart
/// AppErrorView(
///   message: state.errorMessage,
///   onRetry: () => context.read<ProfileBloc>().add(const ProfileRequested()),
/// )
/// ```
class AppErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const AppErrorView({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Iconsax.danger, size: 60, color: AppColors.errorColor),
            const SizedBox(height: 16),
            Text(
              message.isEmpty ? 'Something went wrong' : message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
