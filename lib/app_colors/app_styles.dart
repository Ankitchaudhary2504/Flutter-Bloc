import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Static decoration/style helpers shared across the app.
class AppStyles {
  const AppStyles._();

  // Color(0x0A000000) = black at 4% opacity — kept as a literal so
  // BoxShadow can be const and is not re-allocated on every build.
  static const BoxShadow _cardShadow = BoxShadow(
    color: Color(0x0A000000),
    blurRadius: 8,
    offset: Offset(0, 2),
  );

  /// Standard white card with grey border and soft drop shadow.
  static BoxDecoration cardDecoration({double radius = 12}) => BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.greyShade200),
        boxShadow: const [_cardShadow],
      );
}
