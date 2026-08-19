import 'package:flutter/material.dart';

/// Central colour palette for the app.
///
/// TODO: Replace [primaryColor] / [secondaryColor] with your brand colours
/// when starting a new project. Every other token derives its meaning from
/// these two, so changing them re-themes the whole app.
class AppColors {
  static const Color primaryColor   = Color(0xFF2F54EB); // brand primary
  static const Color secondaryColor = Color(0xFF13A085); // brand secondary

  // On-primary — use for text/icons placed ON primaryColor surfaces
  static const Color onPrimary      = Colors.white;
  static const Color onPrimaryMuted = Color(0xCCFFFFFF); // 80% white

  // Neutral shades
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color black87 = Colors.black87;
  static const Color black54 = Colors.black54;
  static const Color greyShade50  = Color(0xFFFAFAFA);
  static const Color greyShade100 = Color(0xFFF5F5F5);
  static const Color greyShade200 = Color(0xFFEEEEEE);
  static const Color greyShade300 = Color(0xFFE0E0E0);
  static const Color greyShade400 = Color(0xFFBDBDBD);
  static const Color greyShade500 = Color(0xFF9E9E9E);
  static const Color greyShade700 = Color(0xFF616161);

  // Functional colours
  static const Color errorColor   = Color(0xFFD32F2F);
  static const Color successColor = Color(0xFF388E3C);
  static const Color warningColor = Color(0xFFF9A825);

  // Primary gradient variants
  static const Color primaryColorLight = Color(0xFF5B79F0);
  static const Color primaryColorDark  = Color(0xFF1935A6);

  // Overlays
  static const Color overlayDark = Color(0xCC000000); // 80% black image overlay

  // ── Cycling accent palette ─────────────────────────────────────────────────
  // Handy for list/card visual variety (avatars, category chips, etc.).
  static const List<Color> cardAccentColors = [
    primaryColor,
    secondaryColor,
    Color(0xFF1565C0),
    Color(0xFF6A1B9A),
    Color(0xFFAD1457),
    Color(0xFFE65100),
  ];

  /// Returns the cycling accent colour for list index [i].
  static Color accentAt(int i) => cardAccentColors[i % cardAccentColors.length];
}
