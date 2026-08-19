import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import '../app_colors/app_colors.dart';

/// Camera/Gallery image picker with a shared bottom-sheet source selector.
///
/// Needs a [BuildContext] (GetX's context-free `Get.bottomSheet` is gone).
/// Call it from a widget callback and guard the result with `context.mounted`
/// before using the context again:
///
/// ```dart
/// final file = await AppImagePicker.pickSingle(context);
/// if (!context.mounted || file == null) return;
/// ```
abstract final class AppImagePicker {
  static final _picker = ImagePicker();

  /// Shows Camera / Gallery choice then returns the picked image.
  /// Returns null if the user cancels.
  static Future<XFile?> pickSingle(BuildContext context, {int quality = 85}) async {
    final source = await _showSourceSheet(context);
    if (source == null) return null;
    try {
      return await _picker.pickImage(source: source, imageQuality: quality);
    } catch (_) {
      return null;
    }
  }

  /// Shows Camera / Gallery choice.
  /// Camera: picks 1 image. Gallery: picks multiple images.
  static Future<List<XFile>> pickMultiple(BuildContext context) async {
    final source = await _showSourceSheet(context);
    if (source == null) return [];
    try {
      if (source == ImageSource.camera) {
        final picked = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );
        return picked != null ? [picked] : [];
      } else {
        return await _picker.pickMultiImage(imageQuality: 85);
      }
    } catch (_) {
      return [];
    }
  }

  static Future<ImageSource?> _showSourceSheet(BuildContext context) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _SourcePickerSheet(),
    );
  }
}

class _SourcePickerSheet extends StatelessWidget {
  const _SourcePickerSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.greyShade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Select Image Source',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _SourceTile(
                  icon: Iconsax.camera,
                  label: 'Camera',
                  onTap: () => Navigator.of(context).pop(ImageSource.camera),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SourceTile(
                  icon: Iconsax.gallery,
                  label: 'Gallery',
                  onTap: () => Navigator.of(context).pop(ImageSource.gallery),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.greyShade500,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.primaryColor.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: AppColors.primaryColor),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
