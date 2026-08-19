import 'package:flutter/material.dart';
import '../../app_colors/app_colors.dart';

/// A section-heading row used inside forms.
///
/// **Without icon** (default) — renders a left coloured accent bar + text.
///
/// **With icon** — renders an icon badge + text + trailing horizontal divider.
///
/// ```dart
/// // Bar style
/// AppFormSectionLabel(label: 'Details')
///
/// // Icon + divider style
/// AppFormSectionLabel(label: 'Personal Information', icon: Iconsax.user)
/// ```
class AppFormSectionLabel extends StatelessWidget {
  final String label;

  /// When provided, renders an icon-badge style with a trailing divider.
  /// When null, renders the accent-bar style.
  final IconData? icon;

  /// Accent colour. Defaults to [AppColors.primaryColor].
  final Color color;

  const AppFormSectionLabel({
    super.key,
    required this.label,
    this.icon,
    this.color = AppColors.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return icon != null ? _iconStyle() : _barStyle();
  }

  Widget _barStyle() {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
      ],
    );
  }

  Widget _iconStyle() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.black87,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 1,
            color: AppColors.greyShade200,
          ),
        ),
      ],
    );
  }
}
