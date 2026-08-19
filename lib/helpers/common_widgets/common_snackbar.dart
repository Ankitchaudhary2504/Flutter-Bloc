import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../app_colors/app_colors.dart';
import '../../app/app_keys.dart';

/// Every snackbar in the app goes through here.
///
/// It uses [appScaffoldMessengerKey] rather than a [BuildContext], because the
/// two biggest callers — [ApiErrorListener] and [SessionExpiryHandler] — are
/// stream listeners with no context. Screens may call it too; there is no
/// reason to have two ways of showing a snackbar.
///
/// (Under GetX these appeared at the top of the screen. Material's
/// [SnackBar] is a bottom-anchored, floating component; that's the platform
/// convention and what you get now.)
abstract final class CommonSnackbar {
  static void success({required String title, required String message}) =>
      _show(
        title: title,
        message: message,
        background: AppColors.successColor,
        icon: Iconsax.tick_circle,
        duration: const Duration(seconds: 3),
      );

  static void error({required String title, required String message}) => _show(
        title: title,
        message: message,
        background: AppColors.errorColor,
        icon: Iconsax.close_circle,
        duration: const Duration(seconds: 4),
      );

  static void info({required String title, required String message}) => _show(
        title: title,
        message: message,
        background: AppColors.primaryColor,
        icon: Iconsax.info_circle,
        duration: const Duration(seconds: 3),
      );

  static void _show({
    required String title,
    required String message,
    required Color background,
    required IconData icon,
    required Duration duration,
  }) {
    final messenger = appScaffoldMessengerKey.currentState;
    // No messenger yet (called before the first frame, or in a unit test) —
    // drop it rather than throwing.
    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: background,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(12),
          duration: duration,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (message.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        message,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }
}
